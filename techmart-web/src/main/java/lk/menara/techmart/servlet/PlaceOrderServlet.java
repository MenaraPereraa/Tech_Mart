package lk.menara.techmart.servlet;

import com.google.gson.Gson;
import jakarta.ejb.EJB;
import jakarta.inject.Inject;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.menara.techmart.core.entity.Product;
import lk.menara.techmart.core.entity.Order;
import lk.menara.techmart.core.entity.Payment;
import lk.menara.techmart.core.entity.User;
import lk.menara.techmart.core.service.OrderServiceInterface;
import lk.menara.techmart.core.service.PaymentServiceInterface;
import lk.menara.techmart.ejb.bean.CartBean;
import lk.menara.techmart.ejb.messaging.MailService;
import lk.menara.techmart.payment.PaymentGatewayBean;
import lk.menara.techmart.payment.PaymentFormData;

import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/PlaceOrderServlet")
public class PlaceOrderServlet extends HttpServlet {
    private static final Logger LOGGER = Logger.getLogger(PlaceOrderServlet.class.getName());

    @EJB
    private OrderServiceInterface orderService;

    @EJB
    private PaymentServiceInterface paymentService;

    @EJB
    private MailService mailService;

    @EJB
    private PaymentGatewayBean paymentGateway;

    @Inject
    private CartBean cartBean;

    private final Gson gson = new Gson();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        response.setContentType("application/json;charset=UTF-8");
        Map<String, Object> responseMap = new HashMap<>();

        HttpSession session = request.getSession(false);
        User user = session != null ? (User) session.getAttribute("user") : null;
        Object role = session != null ? session.getAttribute("role") : null;
        if (user == null || role == null
                || !"BUYER".equals(role.toString().trim().toUpperCase(java.util.Locale.ROOT))) {
            response.sendRedirect(request.getContextPath() + "/SignIn.jsp");
            return;
        }

        if (cartBean.getCartItems().isEmpty()) {
            responseMap.put("success", false);
            responseMap.put("message", "Cart is empty");
            response.getWriter().write(gson.toJson(responseMap));
            return;
        }

        try {
            String name    = request.getParameter("name");
            String phone   = request.getParameter("phone");
            String email   = request.getParameter("email");
            String address = request.getParameter("address");

            if (name == null || phone == null || email == null || address == null ||
                    name.isBlank() || phone.isBlank() || email.isBlank() || address.isBlank()) {
                throw new Exception("Missing required fields");
            }

            String[] selectedIds = request.getParameterValues("selectedProducts");
            if (selectedIds == null || selectedIds.length == 0) {
                responseMap.put("success", false);
                responseMap.put("message", "No items selected for checkout");
                response.getWriter().write(gson.toJson(responseMap));
                return;
            }

            Set<Integer> selectedSet = new HashSet<>();
            for (String id : selectedIds) {
                try { selectedSet.add(Integer.parseInt(id)); } catch (NumberFormatException ignored) {}
            }

            Map<Product, Integer> itemsToOrder = new LinkedHashMap<>();
            for (Map.Entry<Product, Integer> entry : cartBean.getCartItems().entrySet()) {
                if (selectedSet.contains(entry.getKey().getId())) {
                    itemsToOrder.put(entry.getKey(), entry.getValue());
                }
            }

            if (itemsToOrder.isEmpty()) {
                responseMap.put("success", false);
                responseMap.put("message", "No items selected for checkout");
                response.getWriter().write(gson.toJson(responseMap));
                return;
            }

            BigDecimal selectedTotal = BigDecimal.ZERO;
            Map<Integer, BigDecimal> orderAmounts = new LinkedHashMap<>();
            List<Integer> createdOrderIds = new ArrayList<>();
            for (Map.Entry<Product, Integer> entry : itemsToOrder.entrySet()) {
                BigDecimal lineAmount = BigDecimal.valueOf(entry.getKey().getPrice())
                        .multiply(BigDecimal.valueOf(entry.getValue()))
                        .setScale(2, RoundingMode.HALF_UP);
                int orderId = orderService.createPendingOrder(
                        entry.getKey().getId(),
                        entry.getValue(),
                        name, phone, email, address, user
                );
                createdOrderIds.add(orderId);
                orderAmounts.put(orderId, lineAmount);
                selectedTotal = selectedTotal.add(lineAmount);
            }

            int masterOrderId = createdOrderIds.get(0);

            PaymentFormData formData = paymentGateway.preparePayment(
                    String.valueOf(masterOrderId),
                    selectedTotal.doubleValue(),
                    name,
                    "",
                    email,
                    phone,
                    address,
                    "Colombo"
            );

            List<Payment> pendingPayments = new ArrayList<>(createdOrderIds.size());
            for (Integer orderId : createdOrderIds) {
                Order order = new Order();
                order.setId(orderId);
                Payment payment = new Payment();
                payment.setTransactionId(formData.getOrderId());
                payment.setAmount(orderAmounts.get(orderId).doubleValue());
                payment.setStatus("PENDING");
                payment.setPaymentMethod("PayHere");
                payment.setOrder(order);
                pendingPayments.add(payment);
            }
            paymentService.createPendingPayments(pendingPayments);

            for (Product p : itemsToOrder.keySet()) {
                cartBean.removeItem(p.getId());
            }

            try {
                mailService.sendOrderConfirmationEmailAsync(masterOrderId, createdOrderIds);
            } catch (RuntimeException e) {
                LOGGER.log(Level.SEVERE,
                        "Could not enqueue pending order receipt for order batch rooted at " + masterOrderId
                                + "; checkout will continue.",
                        e);
            }

            responseMap.put("success", true);
            responseMap.put("formData", formData);

        } catch (IllegalStateException e) {


            responseMap.put("success", false);
            responseMap.put("message", e.getMessage());
        } catch (Exception e) {
            responseMap.put("success", false);
            responseMap.put("message", "Failed to create order: " + e.getMessage());
        }

        response.getWriter().write(gson.toJson(responseMap));
    }
}