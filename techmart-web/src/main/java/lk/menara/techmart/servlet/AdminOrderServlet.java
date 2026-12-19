package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import lk.menara.techmart.core.entity.Staff;
import lk.menara.techmart.core.service.OrderServiceInterface;

import java.io.IOException;
import java.util.List;
import java.util.Locale;
import java.util.Set;

@WebServlet(name = "AdminOrderServlet", urlPatterns = {"/admin/orders"})
public class AdminOrderServlet extends HttpServlet {
    private static final Set<String> ALLOWED_STATUSES =
            Set.of("PENDING", "PROCESSING", "CANCELLED");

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

        if (!"SELLER".equals(getNormalizedRole(req.getSession(false)))) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Only sellers may update order statuses.");
            return;
        }

        String action = req.getParameter("action");

        if (!"update".equals(action)) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid order action.");
            return;
        }

        int id;
        try {
            id = Integer.parseInt(req.getParameter("id"));
        } catch (NumberFormatException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid order ID.");
            return;
        }

        String status = req.getParameter("status");
        if (status == null) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid order status.");
            return;
        }
        status = status.trim().toUpperCase(Locale.ROOT);
        if ("COMPLETED".equals(status)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Completed status is controlled by verified payment.");
            return;
        }
        if (!ALLOWED_STATUSES.contains(status)) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid order status.");
            return;
        }

        try {
            orderService.updateOrderStatus(id, status);
        } catch (IllegalArgumentException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, e.getMessage());
            return;
        } catch (IllegalStateException e) {
            resp.sendError(HttpServletResponse.SC_CONFLICT, e.getMessage());
            return;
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

    private String getNormalizedRole(HttpSession session) {
        if (session == null) return "";
        Object staffAttribute = session.getAttribute("staffUser");
        if (staffAttribute instanceof Staff staff && staff.getRole() != null
                && staff.getRole().getRoleName() != null) {
            return staff.getRole().getRoleName().trim().toUpperCase(Locale.ROOT);
        }
        Object role = session.getAttribute("role");
        return role == null ? "" : role.toString().trim().toUpperCase(Locale.ROOT);
    }
}
