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
import lk.menara.techmart.core.entity.User;
import lk.menara.techmart.core.service.OrderServiceInterface;
import lk.menara.techmart.ejb.bean.CartBean;
import lk.menara.techmart.ejb.messaging.MailService;
import lk.menara.techmart.payment.PaymentGatewayBean;
import lk.menara.techmart.payment.PaymentFormData;

import java.io.IOException;
import java.util.*;

@WebServlet("/PlaceOrderServlet")
public class PlaceOrderServlet extends HttpServlet {

    @EJB
    private OrderServiceInterface orderService;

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

            double selectedTotal = 0.0;
            for (Map.Entry<Product, Integer> entry : itemsToOrder.entrySet()) {
                selectedTotal += entry.getKey().getPrice() * entry.getValue();
            }

            List<Integer> createdOrderIds = new ArrayList<>();
            for (Map.Entry<Product, Integer> entry : itemsToOrder.entrySet()) {
                int orderId = orderService.createPendingOrder(
                        entry.getKey().getId(),
                        entry.getValue(),
                        name, phone, email, address, user
                );
                createdOrderIds.add(orderId);
            }

            int masterOrderId = createdOrderIds.get(0);

            for (Product p : itemsToOrder.keySet()) {
                cartBean.removeItem(p.getId());
            }

            mailService.sendOrderConfirmationEmailAsync(masterOrderId, createdOrderIds);

            PaymentFormData formData = paymentGateway.preparePayment(
                    String.valueOf(masterOrderId),
                    selectedTotal,
                    name,
                    "",
                    email,
                    phone,
                    address,
                    "Colombo"
            );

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