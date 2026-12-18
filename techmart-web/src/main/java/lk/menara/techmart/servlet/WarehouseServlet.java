package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import lk.menara.techmart.core.entity.Warehouse;
import lk.menara.techmart.core.service.WarehouseServiceInterface;
import java.io.IOException;

@WebServlet(name = "WarehouseServlet", urlPatterns = {"/admin/warehouses"})
public class WarehouseServlet extends HttpServlet {

    @EJB
    private WarehouseServiceInterface warehouseService;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (!hasAuthorizedAdminSession(session)) {
            resp.sendRedirect(req.getContextPath() + "/admin/login");
            return;
        }

        req.setAttribute("warehouses", warehouseService.getAllWarehouses());
        req.setAttribute("movements", warehouseService.getAllStockMovements());
        req.getRequestDispatcher("/admin/warehouses.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");

        try {
            if ("add".equals(action)) {
                Warehouse w = new Warehouse();
                w.setName(req.getParameter("name"));
                w.setLocation(req.getParameter("location"));
                w.setActive(true);
                warehouseService.addWarehouse(w);
                warehouseService.recordMovement(null, w, 0, "IN", "New Warehouse: " + w.getName());

            } else if ("update".equals(action)) {
                Integer id = Integer.parseInt(req.getParameter("id"));
                Warehouse w = warehouseService.getWarehouseById(id);
                if (w != null) {
                    w.setName(req.getParameter("name"));
                    w.setLocation(req.getParameter("location"));
                    warehouseService.updateWarehouse(w);
                    warehouseService.recordMovement(null, w, 0, "LOG", "Warehouse Updated: " + w.getName());
                }
            } else if ("toggle".equals(action)) {
                Integer id = Integer.parseInt(req.getParameter("id"));
                boolean status = Boolean.parseBoolean(req.getParameter("status"));
                warehouseService.toggleWarehouseStatus(id, status);
                Warehouse w = warehouseService.getWarehouseById(id);
                String msg = status ? "Activated" : "Deactivated";
                warehouseService.recordMovement(null, w, 0, "LOG", "Warehouse " + msg + ": " + w.getName());
            }
        } catch (Exception e) {
            System.err.println("Error: " + e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/admin/warehouses");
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