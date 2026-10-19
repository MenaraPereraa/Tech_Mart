package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import lk.menara.techmart.core.service.WarehouseServiceInterface;
import java.io.IOException;

@WebServlet(name = "AuditLogServlet", urlPatterns = {"/admin/audit-logs"})
public class AuditLogServlet extends HttpServlet {
    @EJB
    private WarehouseServiceInterface warehouseService;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("staffUser") == null) {
            resp.sendRedirect(req.getContextPath() + "/admin/login");
            return;
        }
        req.setAttribute("movements", warehouseService.getAllStockMovements());
        req.getRequestDispatcher("/admin/audit-logs.jsp").forward(req, resp);
    }
}