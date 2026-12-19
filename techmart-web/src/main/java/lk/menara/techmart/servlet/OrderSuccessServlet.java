package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.menara.techmart.core.dto.InvoiceSummaryDTO;
import lk.menara.techmart.core.entity.User;
import lk.menara.techmart.core.service.OrderServiceInterface;

import java.io.IOException;
import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@WebServlet("/order-success")
public class OrderSuccessServlet extends HttpServlet {
    private static final Pattern ORDER_REFERENCE = Pattern.compile("^ORDER-(\\d+)$");

    @EJB
    private OrderServiceInterface orderService;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        handle(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        handle(request, response);
    }

    private void handle(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = session == null ? null : (User) session.getAttribute("user");
        if (user == null || user.getId() == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Sign in to view this order.");
            return;
        }

        String orderReference = request.getParameter("order_id");
        Matcher matcher = orderReference == null ? null : ORDER_REFERENCE.matcher(orderReference.trim());
        if (matcher == null || !matcher.matches()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid order reference.");
            return;
        }

        int orderId;
        try {
            orderId = Integer.parseInt(matcher.group(1));
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid order reference.");
            return;
        }

        String orderStatus = orderService.getOrderStatusForUser(orderId, user.getId());
        if (orderStatus == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Order not found.");
            return;
        }
        orderStatus = normalizeOrderStatus(orderStatus);
        String paymentStatus = orderService.getPaymentStatusForUser(orderId, user.getId());
        boolean paymentVerified = "COMPLETED".equals(normalizeOrderStatus(paymentStatus));

        request.setAttribute("orderReference", "ORDER-" + orderId);
        request.setAttribute("orderId", orderId);
        request.setAttribute("orderStatus", orderStatus);
        request.setAttribute("paymentVerified", paymentVerified);
        if (paymentVerified) {
            InvoiceSummaryDTO invoice = orderService.getInvoiceSummaryForUser(orderId, user.getId());
            if (invoice != null) {
                request.setAttribute("orderReference", invoice.getOrderReference());
                request.setAttribute("transactionId", invoice.getTransactionId());
                request.setAttribute("invoiceItems", invoice.getItems());
                request.setAttribute("invoiceTotal", invoice.getTotal());
            }
        }

        response.setHeader("ngrok-skip-browser-warning", "true");
        request.getRequestDispatcher("/orderSuccess.jsp").forward(request, response);
    }

    private String normalizeOrderStatus(String status) {
        String normalized = status == null ? "PENDING" : status.trim().toUpperCase(Locale.ROOT);
        if ("PAID".equals(normalized)) {
            return "COMPLETED";
        }
        return normalized;
    }
}