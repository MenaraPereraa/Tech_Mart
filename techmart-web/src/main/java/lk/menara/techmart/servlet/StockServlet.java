package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.menara.techmart.core.dto.ProductDTO;
import lk.menara.techmart.core.entity.Product;
import lk.menara.techmart.core.entity.Staff;
import lk.menara.techmart.core.entity.Warehouse;
import lk.menara.techmart.core.entity.WarehouseStock;
import lk.menara.techmart.core.service.ProductInterface;
import lk.menara.techmart.core.service.StockServiceInterface;
import lk.menara.techmart.core.service.WarehouseServiceInterface;

import java.io.IOException;
import java.util.Locale;

@WebServlet(name = "StockServlet", urlPatterns = {"/admin/stock"})
public class StockServlet extends HttpServlet {

    @EJB private StockServiceInterface stockService;
    @EJB private ProductInterface productService;
    @EJB private WarehouseServiceInterface warehouseService;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (!hasAuthorizedAdminSession(session)) {
            resp.sendRedirect(req.getContextPath() + "/admin/login");
            return;
        }

        req.setAttribute("stocks", stockService.getAllStockBatches());
        req.setAttribute("products", productService.getAllProducts());
        req.setAttribute("warehouses", warehouseService.getAllWarehouses());

        req.getRequestDispatcher("/admin/stock.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!"WAREHOUSE_ADMIN".equals(getNormalizedRole(req.getSession(false)))) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Only warehouse administrators may receive inbound stock.");
            return;
        }

        String action = req.getParameter("action");

        try {
            if ("add".equals(action)) {
                WarehouseStock ws = new WarehouseStock();

                int productId = Integer.parseInt(req.getParameter("product_id"));
                int warehouseId = Integer.parseInt(req.getParameter("warehouse_id"));

                ProductDTO pDto = productService.getProductById(productId);
                Product productEntity = new Product();
                productEntity.setId(pDto.getId());

                Warehouse w = warehouseService.getWarehouseById(warehouseId);

                ws.setProduct(productEntity);
                ws.setWarehouse(w);

                ws.setStock(Integer.parseInt(req.getParameter("stock")));
                ws.setCostPrice(Double.parseDouble(req.getParameter("cost_price")));
                ws.setSellingPrice(Double.parseDouble(req.getParameter("selling_price")));
                // Batch-code generation is enforced again in StockService and WarehouseStock.

                stockService.addStockBatch(ws);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        resp.sendRedirect(req.getContextPath() + "/admin/stock");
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