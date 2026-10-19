package lk.menara.techmart.ejb.messaging;

import jakarta.annotation.Resource;
import jakarta.ejb.Asynchronous;
import jakarta.ejb.Stateless;
import jakarta.mail.Message;
import jakarta.mail.MessagingException;
import jakarta.mail.Session;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.entity.Order;
import lk.menara.techmart.core.entity.Product;

import java.io.UnsupportedEncodingException;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.Future;

@Stateless
public class MailService {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @Resource(lookup = "mail/TechMartMail")
    private Session mailSession;

    @Asynchronous
    public Future<String> sendOrderConfirmationEmailAsync(int orderId) {
        List<Integer> ids = new ArrayList<>();
        ids.add(orderId);
        return sendOrderConfirmationEmailAsync(orderId, ids);
    }

    @Asynchronous
    public Future<String> sendOrderConfirmationEmailAsync(int masterOrderId, List<Integer> allOrderIds) {
        CompletableFuture<String> result = new CompletableFuture<>();
        try {
            Order master = em.find(Order.class, masterOrderId);
            if (master == null) {
                result.complete("ORDER_NOT_FOUND:" + masterOrderId);
                return result;
            }

            String to = master.getCustomerEmail();
            if (to == null || to.trim().isEmpty()) {
                result.complete("NO_RECIPIENT");
                return result;
            }

            List<OrderLineData> lines = new ArrayList<>();
            double grandTotal = 0.0;

            for (int oid : allOrderIds) {
                Order order = em.find(Order.class, oid);
                if (order == null) continue;

                Product p = order.getProduct();
                String  productName = (p != null) ? p.getTitle() : "Product";
                int     qty         = order.getQuantity() != null ? order.getQuantity() : 0;
                double  unitPrice   = fetchPrice(p);
                double  lineTotal   = unitPrice * qty;
                grandTotal += lineTotal;

                lines.add(new OrderLineData(productName, qty, unitPrice, lineTotal));
            }

            String subject  = "Your TechMart Order #" + master.getId() + " - " + master.getStatus();
            String htmlBody = buildEmailHtml(master, lines, grandTotal);
            sendHtmlEmail(to, subject, htmlBody);

            result.complete("SENT");
        } catch (Exception e) {
            result.completeExceptionally(e);
        }
        return result;
    }

    private double fetchPrice(Product p) {
        if (p == null) return 0.0;
        try {
            return em.createQuery(
                            "SELECT ws.sellingPrice FROM WarehouseStock ws WHERE ws.product.id = :pid",
                            Double.class)
                    .setParameter("pid", p.getId())
                    .setMaxResults(1)
                    .getSingleResult();
        } catch (Exception e) {
            return 0.0;
        }
    }

    private static class OrderLineData {
        String productName;
        int    qty;
        double unitPrice;
        double lineTotal;

        OrderLineData(String productName, int qty, double unitPrice, double lineTotal) {
            this.productName = productName;
            this.qty         = qty;
            this.unitPrice   = unitPrice;
            this.lineTotal   = lineTotal;
        }
    }

    private String buildEmailHtml(Order master, List<OrderLineData> lines, double grandTotal) {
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
        sb.append(".badge{display:inline-block;background:#4caf50;color:#fff;padding:9px 22px;border-radius:5px;font-size:14px;font-weight:bold;}");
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

        // Header
        sb.append("<div class='header'><h1>&#10003; Order Confirmed!</h1><p>Thank you for your purchase</p></div>");

        sb.append("<div class='body'>");
        sb.append("<p class='greeting'>Hi <strong>").append(escapeHtml(master.getCustomerName())).append("</strong>,</p>");
        sb.append("<p class='confirm-msg'>We have received your order <strong>#").append(master.getId())
                .append("</strong> and it has been confirmed!</p>");
        sb.append("<div class='badge-wrap'><div class='badge'>Order Status: ").append(escapeHtml(master.getStatus())).append("</div></div>");

        // Order Summary
        sb.append("<div class='section'>");
        sb.append("<div class='section-title'>&#128230; Order Summary</div>");

        for (OrderLineData line : lines) {
            sb.append("<div class='item'>");
            sb.append("<div class='item-name'>").append(escapeHtml(line.productName)).append("</div>");
            sb.append("<div class='item-row'><span>Quantity:</span><span>").append(line.qty).append("</span></div>");
            sb.append("<div class='item-row'><span>Price (each):</span><span>LKR ").append(String.format("%.2f", line.unitPrice)).append("</span></div>");
            sb.append("<div class='item-row bold'><span>Total:</span><span>LKR ").append(String.format("%.2f", line.lineTotal)).append("</span></div>");
            sb.append("</div>");
        }

        sb.append("<div class='grand-total'><span>Grand Total</span><span>LKR ").append(String.format("%.2f", grandTotal)).append("</span></div>");
        sb.append("</div>");

        sb.append("<div class='section'>");
        sb.append("<div class='section-title'>&#128205; Delivery Information</div>");
        sb.append("<div class='info-row'><span class='info-label'>Name:</span><span>").append(escapeHtml(master.getCustomerName())).append("</span></div>");
        sb.append("<div class='info-row'><span class='info-label'>Phone:</span><span>").append(escapeHtml(master.getCustomerPhone())).append("</span></div>");
        sb.append("<div class='info-row'><span class='info-label'>Email:</span><span>").append(escapeHtml(master.getCustomerEmail())).append("</span></div>");
        sb.append("<div class='info-row'><span class='info-label'>Address:</span><span>").append(escapeHtml(master.getDeliveryAddress())).append("</span></div>");
        sb.append("</div>");

        sb.append("</div></div></body></html>");
        return sb.toString();
    }

    private void sendHtmlEmail(String to, String subject, String htmlBody)
            throws MessagingException, UnsupportedEncodingException {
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