package lk.menara.techmart.ejb.messaging;

import jakarta.ejb.Asynchronous;
import jakarta.ejb.Stateless;
import jakarta.mail.Message;
import jakarta.mail.MessagingException;
import jakarta.mail.Session;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;
import javax.naming.InitialContext;
import javax.naming.NamingException;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.entity.Order;
import lk.menara.techmart.core.entity.Payment;
import lk.menara.techmart.core.entity.Product;

import java.io.UnsupportedEncodingException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.Future;
import java.util.logging.Level;
import java.util.logging.Logger;

@Stateless
public class MailService {
    private static final Logger LOGGER = Logger.getLogger(MailService.class.getName());

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @Asynchronous
    public Future<String> sendOrderConfirmationEmailAsync(int orderId) {
        return sendOrderConfirmationEmailAsync(orderId, List.of(orderId));
    }

    @Asynchronous
    public Future<String> sendOrderConfirmationEmailAsync(int masterOrderId, List<Integer> allOrderIds) {
        CompletableFuture<String> result = new CompletableFuture<>();
        String recipient = null;
        try {
            List<Integer> orderIds = normalizeOrderIds(allOrderIds);
            if (!orderIds.contains(masterOrderId)) {
                throw new IllegalArgumentException("The master order must be included in the receipt batch.");
            }
            List<Order> orders = loadOrders(orderIds);
            Order master = findOrder(orders, masterOrderId);
            recipient = requireRecipient(master);
            List<OrderLineData> lines = loadOrderLines(orderIds, orders, "PENDING");
            BigDecimal grandTotal = lines.stream()
                    .map(line -> line.lineTotal)
                    .reduce(BigDecimal.ZERO, BigDecimal::add);
            String subject = "Order Received - Payment Pending - TechMart Order #" + master.getId();
            sendHtmlEmail(recipient, subject, buildEmailHtml(master, lines, grandTotal, false, null));
            LOGGER.log(Level.INFO,
                    "Pending order receipt sent for order batch rooted at {0} to {1}.",
                    new Object[]{masterOrderId, recipient});
            result.complete("SENT");
        } catch (RuntimeException | MessagingException | UnsupportedEncodingException | NamingException e) {
            LOGGER.log(Level.SEVERE,
                    "Pending order receipt failed for order batch rooted at " + masterOrderId
                            + " (recipient=" + recipient + ").",
                    e);
            result.completeExceptionally(e);
        }
        return result;
    }

    @Asynchronous
    public Future<String> sendPaymentVerifiedEmailAsync(
            String orderRef, String transactionId, List<Integer> completedOrderIds) {
        CompletableFuture<String> result = new CompletableFuture<>();
        String recipient = null;
        try {
            List<Integer> orderIds = normalizeOrderIds(completedOrderIds);
            List<Order> orders = loadOrders(orderIds);
            List<OrderLineData> lines = loadOrderLines(orderIds, orders, "COMPLETED");
            Order master = findOrder(orders, Collections.min(orderIds));
            recipient = requireRecipient(master);
            BigDecimal grandTotal = lines.stream()
                    .map(line -> line.lineTotal)
                    .reduce(BigDecimal.ZERO, BigDecimal::add);
            String subject = "Payment Verified / Invoice - TechMart Order #" + master.getId();
            sendHtmlEmail(recipient, subject,
                    buildEmailHtml(master, lines, grandTotal, true, transactionId));
            LOGGER.log(Level.INFO,
                    "Payment verification invoice sent for {0}, covering {1} order(s), to {2}.",
                    new Object[]{orderRef, orderIds.size(), recipient});
            result.complete("SENT");
        } catch (RuntimeException | MessagingException | UnsupportedEncodingException | NamingException e) {
            LOGGER.log(Level.SEVERE,
                    "Payment verification invoice failed for order batch " + orderRef
                            + " (recipient=" + recipient + ").",
                    e);
            result.completeExceptionally(e);
        }
        return result;
    }

    private List<Integer> normalizeOrderIds(List<Integer> orderIds) {
        if (orderIds == null || orderIds.isEmpty() || orderIds.stream().anyMatch(Objects::isNull)) {
            throw new IllegalArgumentException("At least one valid order ID is required for email.");
        }
        return new ArrayList<>(new LinkedHashSet<>(orderIds));
    }

    private List<Order> loadOrders(List<Integer> orderIds) {
        List<Order> orders = em.createQuery(
                        "SELECT o FROM Order o LEFT JOIN FETCH o.product WHERE o.id IN :orderIds ORDER BY o.id",
                        Order.class)
                .setParameter("orderIds", orderIds)
                .getResultList();
        if (orders.size() != orderIds.size()) {
            throw new IllegalStateException("One or more orders in the email batch could not be loaded.");
        }
        return orders;
    }

    private Order findOrder(List<Order> orders, int orderId) {
        return orders.stream()
                .filter(order -> orderId == order.getId())
                .findFirst()
                .orElseThrow(() -> new IllegalStateException("Order " + orderId + " was not found."));
    }

    private String requireRecipient(Order order) {
        String to = order.getCustomerEmail();
        if (to == null || to.isBlank()) {
            throw new IllegalStateException("Order " + order.getId() + " has no customer email recipient.");
        }
        return to.trim();
    }

    private List<OrderLineData> loadOrderLines(
            List<Integer> orderIds, List<Order> orders, String expectedStatus) {
        List<Payment> payments = em.createQuery(
                        "SELECT p FROM Payment p JOIN FETCH p.order o LEFT JOIN FETCH o.product " +
                                "WHERE o.id IN :orderIds ORDER BY o.id",
                        Payment.class)
                .setParameter("orderIds", orderIds)
                .getResultList();
        Map<Integer, Payment> paymentsByOrderId = new HashMap<>();
        for (Payment payment : payments) {
            Integer orderId = payment.getOrder().getId();
            if (paymentsByOrderId.put(orderId, payment) != null) {
                throw new IllegalStateException("Multiple payments found for order " + orderId + ".");
            }
        }

        List<OrderLineData> lines = new ArrayList<>(orders.size());
        for (Order order : orders) {
            Payment payment = paymentsByOrderId.get(order.getId());
            if (payment == null || payment.getAmount() == null
                    || !Double.isFinite(payment.getAmount()) || payment.getAmount() <= 0) {
                throw new IllegalStateException("A valid payment amount is missing for order " + order.getId() + ".");
            }
            if (!expectedStatus.equals(normalizeStatus(payment.getStatus()))
                    || !expectedStatus.equals(normalizeStatus(order.getStatus()))) {
                throw new IllegalStateException(
                        "Cannot send this email while payment/order status for order " + order.getId()
                                + " is not " + expectedStatus + ".");
            }
            Product product = order.getProduct();
            int quantity = order.getQuantity() == null ? 0 : order.getQuantity();
            if (product == null || product.getTitle() == null || quantity <= 0) {
                throw new IllegalStateException("Order " + order.getId() + " has incomplete invoice details.");
            }
            BigDecimal lineTotal = BigDecimal.valueOf(payment.getAmount()).setScale(2, RoundingMode.HALF_UP);
            BigDecimal unitPrice = lineTotal.divide(BigDecimal.valueOf(quantity), 2, RoundingMode.HALF_UP);
            lines.add(new OrderLineData(product.getTitle(), quantity, unitPrice, lineTotal));
        }
        return lines;
    }

    private String normalizeStatus(String status) {
        return status == null ? "" : status.trim().toUpperCase(Locale.ROOT);
    }

    private static class OrderLineData {
        String productName;
        int    qty;
        BigDecimal unitPrice;
        BigDecimal lineTotal;

        OrderLineData(String productName, int qty, BigDecimal unitPrice, BigDecimal lineTotal) {
            this.productName = productName;
            this.qty         = qty;
            this.unitPrice   = unitPrice;
            this.lineTotal   = lineTotal;
        }
    }

    private String buildEmailHtml(
            Order master, List<OrderLineData> lines, BigDecimal grandTotal,
            boolean paymentVerified, String transactionId) {
        StringBuilder sb = new StringBuilder();

        sb.append("<!doctype html><html><head><meta charset='utf-8'/><style>");
        sb.append("*{box-sizing:border-box;margin:0;padding:0;}");
        sb.append("body{font-family:Arial,sans-serif;color:#333;background:#f0f0f0;padding:24px;}");
        sb.append(".wrap{max-width:620px;margin:0 auto;background:#fff;border-radius:10px;overflow:hidden;box-shadow:0 2px 8px rgba(0,0,0,.12);}");
        sb.append(".header{background:#0b6b9a;color:#fff;padding:28px 20px;text-align:center;}");
        sb.append(".header h1{font-size:26px;margin-bottom:6px;}");
        sb.append(".header p{font-size:14px;opacity:.9;}");
        sb.append(".body{padding:24px;}");
        sb.append(".greeting{font-size:15px;margin-bottom:6px;}");
        sb.append(".confirm-msg{font-size:14px;color:#c0392b;margin-top:8px;margin-bottom:18px;}");
        sb.append(".confirm-msg strong{color:#c0392b;}");
        sb.append(".badge-wrap{text-align:center;margin-bottom:22px;}");
        sb.append(".badge{display:inline-block;color:#fff;padding:9px 22px;border-radius:5px;font-size:14px;font-weight:bold;}");
        sb.append(".badge.pending{background:#d97706;}.badge.completed{background:#15803d;}");
        sb.append(".section{border:1px solid #e0e0e0;border-radius:8px;margin-bottom:20px;overflow:hidden;}");
        sb.append(".section-title{font-size:15px;font-weight:bold;padding:12px 16px;color:#444;border-bottom:1px solid #eee;}");
        sb.append(".item{background:#f7f7f7;margin:12px;border-radius:6px;padding:12px 14px;}");
        sb.append(".item-name{font-size:14px;font-weight:bold;color:#0b6b9a;margin-bottom:8px;}");
        sb.append(".item-row{display:flex;justify-content:space-between;font-size:13px;padding:5px 0;border-bottom:1px dashed #ddd;color:#555;}");
        sb.append(".item-row.bold{border-bottom:none;font-weight:bold;color:#222;}");
        sb.append(".grand-total{display:flex;justify-content:space-between;padding:12px 16px;font-size:15px;font-weight:bold;color:#0b6b9a;border-top:2px solid #0b6b9a;}");
        sb.append(".info-row{display:flex;font-size:13px;padding:9px 16px;border-bottom:1px dashed #ddd;color:#555;}");
        sb.append(".info-row:last-child{border-bottom:none;}");
        sb.append(".info-label{min-width:80px;font-weight:bold;color:#333;}");
        sb.append("</style></head><body><div class='wrap'>");

        if (paymentVerified) {
            sb.append("<div class='header'><h1>Payment Verified / Invoice</h1><p>Your payment has been confirmed</p></div>");
        } else {
            sb.append("<div class='header'><h1>Order Received &#8212; Payment Pending</h1><p>We received your order</p></div>");
        }

        sb.append("<div class='body'>");
        sb.append("<p class='greeting'>Hi <strong>").append(escapeHtml(master.getCustomerName())).append("</strong>,</p>");
        if (paymentVerified) {
            sb.append("<p class='confirm-msg'>Payment for order <strong>#").append(master.getId())
                    .append("</strong> has been verified. This email is your invoice.</p>");
        } else {
            sb.append("<p class='confirm-msg'>Order <strong>#").append(master.getId())
                    .append("</strong> is received. Payment is still pending; this is not a payment confirmation.</p>");
        }
        sb.append("<div class='badge-wrap'><div class='badge ")
                .append(paymentVerified ? "completed" : "pending")
                .append("'>")
                .append(paymentVerified ? "Payment Status: COMPLETED" : "Order Received - Payment Pending")
                .append("</div></div>");

        // Order Summary
        sb.append("<div class='section'>");
        sb.append("<div class='section-title'>&#128230; Order Summary</div>");

        for (OrderLineData line : lines) {
            sb.append("<div class='item'>");
            sb.append("<div class='item-name'>").append(escapeHtml(line.productName)).append("</div>");
            sb.append("<div class='item-row'><span>Quantity:</span><span>").append(line.qty).append("</span></div>");
            sb.append("<div class='item-row'><span>Price (each):</span><span>LKR ").append(line.unitPrice.toPlainString()).append("</span></div>");
            sb.append("<div class='item-row bold'><span>Total:</span><span>LKR ").append(line.lineTotal.toPlainString()).append("</span></div>");
            sb.append("</div>");
        }

        sb.append("<div class='grand-total'><span>Grand Total</span><span>LKR ").append(grandTotal.setScale(2, RoundingMode.HALF_UP).toPlainString()).append("</span></div>");
        sb.append("</div>");

        sb.append("<div class='section'>");
        sb.append("<div class='section-title'>&#128205; Delivery Information</div>");
        sb.append("<div class='info-row'><span class='info-label'>Name:</span><span>").append(escapeHtml(master.getCustomerName())).append("</span></div>");
        sb.append("<div class='info-row'><span class='info-label'>Phone:</span><span>").append(escapeHtml(master.getCustomerPhone())).append("</span></div>");
        sb.append("<div class='info-row'><span class='info-label'>Email:</span><span>").append(escapeHtml(master.getCustomerEmail())).append("</span></div>");
        sb.append("<div class='info-row'><span class='info-label'>Address:</span><span>").append(escapeHtml(master.getDeliveryAddress())).append("</span></div>");
        if (paymentVerified && transactionId != null && !transactionId.isBlank()) {
            sb.append("<div class='info-row'><span class='info-label'>Transaction:</span><span>")
                    .append(escapeHtml(transactionId)).append("</span></div>");
        }
        sb.append("</div>");

        sb.append("</div></div></body></html>");
        return sb.toString();
    }

    private void sendHtmlEmail(String to, String subject, String htmlBody)
            throws MessagingException, UnsupportedEncodingException, NamingException {
        Session mailSession = InitialContext.doLookup("mail/TechMartMail");
        MimeMessage msg = new MimeMessage(mailSession);
        msg.setFrom(new InternetAddress("noreply@techmart.lk", "TechMart Support"));
        msg.setRecipients(Message.RecipientType.TO, InternetAddress.parse(to, false));
        msg.setSubject(subject, "UTF-8");
        msg.setContent(htmlBody, "text/html; charset=utf-8");
        jakarta.mail.Transport.send(msg);
    }

    private String escapeHtml(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
}