package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import lk.menara.techmart.core.service.OrderServiceInterface;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "AdminOrderServlet", urlPatterns = {"/admin/orders"})
public class AdminOrderServlet extends HttpServlet {

    @EJB
    private OrderServiceInterface orderService;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (!hasAuthorizedAdminSession(session)) {
            resp.sendRedirect(req.getContextPath() + "/admin/login");
            return;
        }

        List<lk.menara.techmart.core.dto.OrderDTO> orders = orderService.getAllOrders();
        req.setAttribute("orders", orders == null ? java.util.Collections.emptyList() : orders);
        req.getRequestDispatcher("/admin/orders.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");

        if ("complete".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            orderService.updateOrderStatus(id, "COMPLETED");
        }

        resp.sendRedirect(req.getContextPath() + "/admin/orders");
    }

    private boolean hasAuthorizedAdminSession(HttpSession session) {
        if (session == null) return false;
        if (session.getAttribute("staffUser") != null) return true;
        Object role = session.getAttribute("role");
        return role != null && ("ADMIN".equalsIgnoreCase(role.toString().trim())
                || "SELLER".equalsIgnoreCase(role.toString().trim())
                || "WAREHOUSE_ADMIN".equalsIgnoreCase(role.toString().trim()));
    }
}
