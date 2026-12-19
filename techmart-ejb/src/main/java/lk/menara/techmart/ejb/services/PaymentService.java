package lk.menara.techmart.ejb.services;

import jakarta.ejb.Stateless;
import jakarta.ejb.TransactionAttribute;
import jakarta.ejb.TransactionAttributeType;
import jakarta.ejb.EJB;
import jakarta.annotation.Resource;
import jakarta.persistence.LockModeType;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.transaction.Status;
import jakarta.transaction.Synchronization;
import jakarta.transaction.TransactionSynchronizationRegistry;
import lk.menara.techmart.core.entity.Order;
import lk.menara.techmart.core.entity.Payment;
import lk.menara.techmart.core.service.PaymentServiceInterface;
import lk.menara.techmart.ejb.messaging.MailService;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.logging.Logger;
import java.util.logging.Level;

@Stateless
public class PaymentService implements PaymentServiceInterface {
    private static final Pattern ORDER_REFERENCE = Pattern.compile("^ORDER-(\\d+)$");
    private static final Logger LOGGER = Logger.getLogger(PaymentService.class.getName());

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @EJB
    private MailService mailService;

    @Resource
    private TransactionSynchronizationRegistry transactionRegistry;

    @Override
    public void createPendingPayments(List<Payment> payments) {
        if (payments == null || payments.isEmpty()) {
            throw new IllegalArgumentException("At least one pending payment is required.");
        }
        for (Payment payment : payments) {
            if (payment == null || payment.getOrder() == null
                    || payment.getOrder().getId() == null
                    || payment.getTransactionId() == null || payment.getTransactionId().isBlank()
                    || payment.getAmount() == null || !Double.isFinite(payment.getAmount())
                    || payment.getAmount() <= 0) {
                throw new IllegalArgumentException("Pending payment data is incomplete.");
            }
            payment.setOrder(em.getReference(Order.class, payment.getOrder().getId()));
            payment.setStatus("PENDING");
            em.persist(payment);
        }
    }

    @Override
    public List<Integer> completeVerifiedPayment(String orderReference, String transactionId, BigDecimal amount) {
        if (orderReference == null || orderReference.isBlank()
                || transactionId == null || transactionId.isBlank()
                || amount == null || amount.signum() <= 0) {
            return List.of();
        }

        List<Payment> pendingPayments = findPayments(orderReference);
        if (pendingPayments.isEmpty()) {
            List<Payment> completedPayments = findPayments(transactionId);
            return isDuplicate(orderReference, completedPayments, amount)
                    ? completedPayments.stream().map(payment -> payment.getOrder().getId()).toList()
                    : List.of();
        }

        if (!matchesOrderReference(orderReference, pendingPayments)
                || !matchesAmount(amount, pendingPayments)
                || pendingPayments.stream().anyMatch(payment ->
                payment.getOrder() == null || payment.getOrder().getId() == null)) {
            return List.of();
        }

        if (pendingPayments.stream().allMatch(payment ->
                "COMPLETED".equals(normalizePaymentStatus(payment.getStatus())))) {
            LocalDateTime paymentDate = LocalDateTime.now();
            for (Payment payment : pendingPayments) {
                payment.getOrder().setStatus("COMPLETED");
                payment.setStatus("COMPLETED");
                if (payment.getPaymentDate() == null) {
                    payment.setPaymentDate(paymentDate);
                }
                payment.setTransactionId(transactionId.trim());
            }
            return pendingPayments.stream().map(payment -> payment.getOrder().getId()).toList();
        }
        if (pendingPayments.stream().anyMatch(payment ->
                !"PENDING".equals(normalizePaymentStatus(payment.getStatus())))) {
            return List.of();
        }

        List<Integer> completedOrderIds = new ArrayList<>(pendingPayments.size());
        LocalDateTime paymentDate = LocalDateTime.now();
        for (Payment payment : pendingPayments) {
            Order order = payment.getOrder();
            order.setStatus("COMPLETED");
            payment.setTransactionId(transactionId);
            payment.setStatus("COMPLETED");
            if (payment.getPaymentDate() == null) {
                payment.setPaymentDate(paymentDate);
            }
            completedOrderIds.add(order.getId());
        }
        return completedOrderIds;
    }

    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    @Override
    public void markPaymentCompleted(String orderRef, String transactionId) {
        if (orderRef == null || orderRef.isBlank()) {
            throw new IllegalArgumentException("A valid order reference is required.");
        }
        String canonicalRef = orderRef.trim();

        Matcher matcher = ORDER_REFERENCE.matcher(canonicalRef);
        if (!matcher.matches()) {
            throw new IllegalArgumentException("Order reference is not canonical.");
        }

        int rootOrderId;
        try {
            rootOrderId = Integer.parseInt(matcher.group(1));
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Order reference contains an invalid order ID.", e);
        }

        Order rootOrder = em.find(Order.class, rootOrderId, LockModeType.PESSIMISTIC_WRITE);
        if (rootOrder == null) {
            throw new IllegalStateException("Order " + canonicalRef + " does not exist.");
        }

        String cleanTx = transactionId == null || transactionId.isBlank() ? null : transactionId.trim();
        if (cleanTx != null && cleanTx.length() > 100) {
            throw new IllegalArgumentException("Transaction ID exceeds the supported length.");
        }

        List<Payment> rootPayments = em.createQuery(
                        "SELECT p FROM Payment p JOIN FETCH p.order o WHERE o.id = :orderId ORDER BY p.id",
                        Payment.class)
                .setParameter("orderId", rootOrderId)
                .setLockMode(LockModeType.PESSIMISTIC_WRITE)
                .getResultList();
        if (rootPayments.isEmpty()) {
            throw new IllegalStateException("No payment was found for root order " + canonicalRef);
        }

        Set<String> batchKeys = new LinkedHashSet<>();
        batchKeys.add(canonicalRef);
        if (cleanTx != null) {
            batchKeys.add(cleanTx);
        }
        for (Payment payment : rootPayments) {
            String storedReference = payment.getTransactionId();
            if (storedReference != null && !storedReference.isBlank()) {
                batchKeys.add(storedReference.trim());
            }
        }

        List<Payment> batchPayments = em.createQuery(
                        "SELECT p FROM Payment p JOIN FETCH p.order o " +
                                "WHERE p.transactionId IN :batchKeys ORDER BY p.id",
                        Payment.class)
                .setParameter("batchKeys", batchKeys)
                .setLockMode(LockModeType.PESSIMISTIC_WRITE)
                .getResultList();

        Map<Integer, Order> ordersById = new LinkedHashMap<>();
        ordersById.put(rootOrderId, rootOrder);
        for (Payment payment : batchPayments) {
            if (payment.getOrder() != null && payment.getOrder().getId() != null) {
                ordersById.put(payment.getOrder().getId(), payment.getOrder());
            }
        }

        List<Payment> payments = em.createQuery(
                        "SELECT p FROM Payment p JOIN FETCH p.order o " +
                                "WHERE o.id IN :orderIds ORDER BY p.id",
                        Payment.class)
                .setParameter("orderIds", ordersById.keySet())
                .setLockMode(LockModeType.PESSIMISTIC_WRITE)
                .getResultList();
        if (payments.size() != ordersById.size()) {
            throw new IllegalStateException(
                    "Payment batch for " + canonicalRef + " is incomplete: expected "
                            + ordersById.size() + " payment(s), found " + payments.size() + ".");
        }

        LocalDateTime now = LocalDateTime.now();
        boolean hasRealTransactionId = cleanTx != null && !ORDER_REFERENCE.matcher(cleanTx).matches();
        boolean newlyCompleted = payments.stream().anyMatch(payment ->
                !"COMPLETED".equals(normalizeStatus(payment.getStatus()))
                        || !"COMPLETED".equals(normalizeStatus(payment.getOrder().getStatus())));
        for (Order order : ordersById.values()) {
            order.setStatus("COMPLETED");
        }
        for (Payment payment : payments) {
            if (!"COMPLETED".equals(normalizeStatus(payment.getStatus()))) {
                payment.setStatus("COMPLETED");
            }
            if (payment.getPaymentDate() == null) {
                payment.setPaymentDate(now);
            }
            if (hasRealTransactionId) {
                payment.setTransactionId(cleanTx);
            }
        }
        LOGGER.log(Level.INFO, "Marked payment batch {0} as COMPLETED for {1} order(s).",
                new Object[]{canonicalRef, ordersById.size()});
        if (newlyCompleted) {
            List<Integer> completedOrderIds = new ArrayList<>(ordersById.keySet());
            try {
                transactionRegistry.registerInterposedSynchronization(new Synchronization() {
                    @Override
                    public void beforeCompletion() {
                    }

                    @Override
                    public void afterCompletion(int status) {
                        if (status != Status.STATUS_COMMITTED) {
                            return;
                        }
                        try {
                            mailService.sendPaymentVerifiedEmailAsync(canonicalRef, cleanTx, completedOrderIds);
                        } catch (RuntimeException e) {
                            LOGGER.log(Level.SEVERE,
                                    "Could not enqueue payment verification invoice for " + canonicalRef
                                            + "; payment completion remains committed.",
                                    e);
                        }
                    }
                });
            } catch (RuntimeException e) {
                LOGGER.log(Level.SEVERE,
                        "Could not schedule payment verification invoice for " + canonicalRef
                                + "; payment completion will continue.",
                        e);
            }
        }
    }

    private List<Payment> findPayments(String transactionId) {
        return em.createQuery(
                        "SELECT p FROM Payment p JOIN FETCH p.order " +
                                "WHERE p.transactionId = :transactionId ORDER BY p.order.id",
                        Payment.class)
                .setParameter("transactionId", transactionId)
                .getResultList();
    }

    private boolean isDuplicate(String orderReference, List<Payment> payments, BigDecimal amount) {
        return !payments.isEmpty()
                && matchesOrderReference(orderReference, payments)
                && matchesAmount(amount, payments)
                && payments.stream().allMatch(payment -> {
            return "COMPLETED".equals(normalizePaymentStatus(payment.getStatus()))
                    && payment.getOrder() != null
                    && "COMPLETED".equals(normalizeOrderStatus(payment.getOrder().getStatus()));
        });
    }

    private boolean matchesOrderReference(String orderReference, List<Payment> payments) {
        Integer firstOrderId = payments.stream()
                .map(Payment::getOrder)
                .filter(order -> order != null)
                .map(Order::getId)
                .filter(id -> id != null)
                .min(Integer::compareTo)
                .orElse(null);
        return firstOrderId != null && orderReference.equals("ORDER-" + firstOrderId);
    }

    private boolean matchesAmount(BigDecimal callbackAmount, List<Payment> payments) {
        if (payments.stream().anyMatch(payment -> payment.getAmount() == null)) {
            return false;
        }
        BigDecimal expectedAmount = payments.stream()
                .map(Payment::getAmount)
                .map(BigDecimal::valueOf)
                .reduce(BigDecimal.ZERO, BigDecimal::add)
                .setScale(2, RoundingMode.HALF_UP);
        return callbackAmount.compareTo(expectedAmount) == 0;
    }

    private String normalizeStatus(String status) {
        return status == null ? "" : status.trim().toUpperCase(Locale.ROOT);
    }

    private String normalizePaymentStatus(String status) {
        String normalized = normalizeStatus(status);
        return "PAID".equals(normalized) ? "COMPLETED" : normalized;
    }

    private String normalizeOrderStatus(String status) {
        String normalized = normalizeStatus(status);
        return "PAID".equals(normalized) ? "COMPLETED" : normalized;
    }
}
