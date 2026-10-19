package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.menara.techmart.core.entity.User;
import lk.menara.techmart.core.service.OrderServiceInterface;
import lk.menara.techmart.ejb.bean.CartBean;
import lk.menara.techmart.ejb.messaging.MailService;

import java.io.IOException;
@WebServlet("/order-success")
public class OrderSuccessServlet extends HttpServlet {

    @EJB
    private OrderServiceInterface orderService;

    @EJB
    private MailService mailService;

    @Inject
    private CartBean cartBean;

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

        response.setHeader("ngrok-skip-browser-warning", "true");

        HttpSession session = request.getSession(false);
        User user = session != null ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/SignIn.jsp");
            return;
        }

        String orderIdStr = request.getParameter("order_id");

        if (orderIdStr != null && !orderIdStr.isEmpty()) {
            try {
                int orderId = Integer.parseInt(orderIdStr);
                orderService.updateOrderStatus(orderId, "Processing");
                mailService.sendOrderConfirmationEmailAsync(orderId);
                System.out.println("Order #" + orderId + " → Processing, email queued");
            } catch (Exception e) {
                System.err.println("Failed to process order: " + e.getMessage());
            }
        }

        if (cartBean != null) {
            cartBean.checkout();
        }

        request.setAttribute("orderId", orderIdStr);
        request.getRequestDispatcher("/orderSuccess.jsp").forward(request, response);
    }
}