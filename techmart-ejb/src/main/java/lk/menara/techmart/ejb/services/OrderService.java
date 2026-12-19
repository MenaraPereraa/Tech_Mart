package lk.menara.techmart.ejb.services;

import jakarta.ejb.EJB;
import jakarta.ejb.Stateless;
import jakarta.ejb.TransactionAttribute;
import jakarta.ejb.TransactionAttributeType;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.dto.InvoiceItemDTO;
import lk.menara.techmart.core.dto.InvoiceSummaryDTO;
import lk.menara.techmart.core.dto.OrderDTO;
import lk.menara.techmart.core.entity.Order;
import lk.menara.techmart.core.entity.Payment;
import lk.menara.techmart.core.entity.Product;
import lk.menara.techmart.core.entity.WarehouseStock;
import lk.menara.techmart.core.entity.User;
import lk.menara.techmart.core.service.OrderServiceInterface;
import lk.menara.techmart.core.websocket.StockWebSocket;
import lk.menara.techmart.ejb.messaging.OrderQueueProducer;

import java.time.LocalDateTime;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.concurrent.Future;

@Stateless
public class OrderService implements OrderServiceInterface {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @EJB
    private OrderQueueProducer producer;

    @Override
    public Order findOrderById(int orderId) {
        return em.find(Order.class, orderId);
    }

    @Override
    public String getOrderStatusForUser(int orderId, Long userId) {
        List<String> statuses = em.createQuery(
                        "SELECT o.status FROM Order o WHERE o.id = :orderId AND o.user.id = :userId",
                        String.class)
                .setParameter("orderId", orderId)
                .setParameter("userId", userId)
                .setMaxResults(1)
                .getResultList();
        return statuses.isEmpty() ? null : normalizeStatus(statuses.get(0));
    }

    @Override
    public String getPaymentStatusForUser(int orderId, Long userId) {
        List<String> statuses = em.createQuery(
                        "SELECT p.status FROM Payment p WHERE p.order.id = :orderId AND p.order.user.id = :userId",
                        String.class)
                .setParameter("orderId", orderId)
                .setParameter("userId", userId)
                .setMaxResults(1)
                .getResultList();
        return statuses.isEmpty() ? null : normalizeStatus(statuses.get(0));
    }

    @Override
    public InvoiceSummaryDTO getInvoiceSummaryForUser(int orderId, Long userId) {
        List<Payment> selectedPayments = em.createQuery(
                        "SELECT p FROM Payment p JOIN FETCH p.order o JOIN FETCH o.product " +
                                "WHERE o.id = :orderId AND o.user.id = :userId ORDER BY p.id",
                        Payment.class)
                .setParameter("orderId", orderId)
                .setParameter("userId", userId)
                .setMaxResults(1)
                .getResultList();
        if (selectedPayments.isEmpty()) {
            return null;
        }

        Payment selectedPayment = selectedPayments.get(0);
        String paymentStatus = normalizeStatus(selectedPayment.getStatus());
        if (!"COMPLETED".equals(paymentStatus) && !"PAID".equals(paymentStatus)) {
            return null;
        }
        String batchReference = selectedPayment.getTransactionId();
        List<Payment> batchPayments;
        if (batchReference == null || batchReference.isBlank()) {
            batchPayments = selectedPayments;
        } else {
            batchPayments = em.createQuery(
                            "SELECT p FROM Payment p JOIN FETCH p.order o JOIN FETCH o.product " +
                                    "WHERE p.transactionId = :batchReference AND o.user.id = :userId ORDER BY o.id",
                            Payment.class)
                    .setParameter("batchReference", batchReference)
                    .setParameter("userId", userId)
                    .getResultList();
        }
        if (batchPayments.isEmpty() || batchPayments.stream().anyMatch(payment -> {
            String status = normalizeStatus(payment.getStatus());
            return !"COMPLETED".equals(status) && !"PAID".equals(status);
        })) {
            return null;
        }

        List<InvoiceItemDTO> items = new ArrayList<>();
        BigDecimal total = BigDecimal.ZERO;
        Integer batchRootOrderId = null;
        for (Payment payment : batchPayments) {
            Order order = payment.getOrder();
            Product product = order.getProduct();
            Double paidAmount = payment.getAmount();
            if (product == null || product.getTitle() == null || order.getQuantity() == null
                    || paidAmount == null || !Double.isFinite(paidAmount) || paidAmount <= 0) {
                return null;
            }
            if (batchRootOrderId == null || order.getId() < batchRootOrderId) {
                batchRootOrderId = order.getId();
            }
            BigDecimal lineTotal = BigDecimal.valueOf(paidAmount).setScale(2, RoundingMode.HALF_UP);
            items.add(new InvoiceItemDTO(product.getTitle(), order.getQuantity(), lineTotal));
            total = total.add(lineTotal);
        }
        String orderReference = batchRootOrderId == null ? "ORDER-" + orderId : "ORDER-" + batchRootOrderId;
        return new InvoiceSummaryDTO(
                orderReference, batchReference, items, total.setScale(2, RoundingMode.HALF_UP));
    }

    @Override
    public int createPendingOrder(int productId, int quantity, String name,
                                  String phone, String email, String address, User user) {

        Product product = em.find(Product.class, productId);
        if (product == null) throw new IllegalArgumentException("Product not found: " + productId);

        synchronized (this) {
            if (product.getStock() < quantity) {
                throw new IllegalStateException("Not enough stock!");
            }

            product.setStock(product.getStock() - quantity);
            em.merge(product);

            List<WarehouseStock> stocks = em.createQuery(
                            "SELECT ws FROM WarehouseStock ws WHERE ws.product.id = :pid ORDER BY ws.id",
                            WarehouseStock.class)
                    .setParameter("pid", productId)
                    .getResultList();

            int toDeduct = quantity;
            for (WarehouseStock ws : stocks) {
                if (toDeduct <= 0) break;
                int available = ws.getStock() == null ? 0 : ws.getStock();
                int deduct = Math.min(available, toDeduct);
                ws.setStock(available - deduct);
                em.merge(ws);
                toDeduct -= deduct;
            }
        }

        Order order = new Order();
        order.setProduct(product);
        order.setQuantity(quantity);
        order.setCustomerName(name);
        order.setCustomerPhone(phone);
        order.setCustomerEmail(email);
        order.setDeliveryAddress(address);
        order.setUser(user);
        order.setStatus("PENDING");
        order.setCreatedAt(LocalDateTime.now());
        em.persist(order);
        em.flush();

        return order.getId();
    }

    @Override
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public void updateOrderStatus(int orderId, String status) {
        Order order = em.find(Order.class, orderId);
        if (order == null) {
            throw new IllegalArgumentException("Order not found: " + orderId);
        }

        String requestedStatus = normalizeStatus(status);
        String currentStatus = normalizeStatus(order.getStatus());
        if ("COMPLETED".equals(requestedStatus) || "PAID".equals(requestedStatus)) {
            throw new IllegalStateException("Order completion is controlled by verified payment.");
        }
        if ("CANCELLED".equals(requestedStatus)) {
            throw new IllegalStateException("Order cancellation is unavailable until a refund policy is implemented.");
        }
        if (!"PENDING".equals(requestedStatus) && !"PROCESSING".equals(requestedStatus)) {
            throw new IllegalArgumentException("Unsupported order status: " + requestedStatus);
        }
        if (requestedStatus.equals(currentStatus)) {
            return;
        }
        if (!"PROCESSING".equals(requestedStatus)) {
            throw new IllegalStateException("An order cannot be returned to PENDING after checkout.");
        }

        List<String> paymentStatuses = em.createQuery(
                        "SELECT p.status FROM Payment p WHERE p.order.id = :orderId",
                        String.class)
                .setParameter("orderId", orderId)
                .getResultList();
        boolean paymentVerified = !paymentStatuses.isEmpty() && paymentStatuses.stream()
                .map(this::normalizeStatus)
                .allMatch(paymentStatus -> "COMPLETED".equals(paymentStatus) || "PAID".equals(paymentStatus));
        if (!paymentVerified) {
            throw new IllegalStateException(
                    "Order status cannot be changed until its linked payment is verified as COMPLETED.");
        }

        order.setStatus(requestedStatus);
    }

    @Override
    public void confirmOrder(int orderId) {
        updateOrderStatus(orderId, "COMPLETED");
    }

    @Override
    public void completeOrder(int orderId) { updateOrderStatus(orderId, "COMPLETED"); }

    @Override
    public List<OrderDTO> getAllOrders() {
        List<Order> orders = em.createQuery(
                        "SELECT o FROM Order o LEFT JOIN FETCH o.product LEFT JOIN FETCH o.user ORDER BY o.id DESC",
                        Order.class)
                .getResultList();

        List<OrderDTO> result = new ArrayList<>();
        for (Order order : orders) {
            OrderDTO dto = new OrderDTO();
            dto.setId(order.getId());
            dto.setQuantity(order.getQuantity());
            dto.setStatus(normalizeStatus(order.getStatus()));
            dto.setCreatedAt(order.getCreatedAt());
            dto.setProductName(order.getProduct() != null ? order.getProduct().getTitle() : "Unknown product");
            dto.setUsername(order.getUser() != null ? order.getUser().getUsername() : "Unknown");
            dto.setCustomerName(order.getCustomerName());
            dto.setCustomerPhone(order.getCustomerPhone());
            dto.setCustomerEmail(order.getCustomerEmail());
            dto.setDeliveryAddress(order.getDeliveryAddress());
            result.add(dto);
        }
        return result;
    }

    @Override
    public OrderDTO getOrderById(Integer id) {
        Order order = em.find(Order.class, id);
        if (order == null) return null;
        return getAllOrders().stream()
                .filter(dto -> dto.getId().equals(id))
                .findFirst()
                .orElse(null);
    }

    private String normalizeStatus(String status) {
        if (status == null || status.trim().isEmpty()) return "PENDING";
        return status.trim().toUpperCase(Locale.ROOT).replace(' ', '_');
    }

    @Override
    public Future<String> sendStockAlertEmail(String email, String messageBody) { return null; }
}