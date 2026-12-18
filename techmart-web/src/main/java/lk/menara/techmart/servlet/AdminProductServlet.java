package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import lk.menara.techmart.core.dto.ProductDTO;
import lk.menara.techmart.core.service.ProductInterface;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;

@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2,
        maxFileSize = 1024 * 1024 * 10,
        maxRequestSize = 1024 * 1024 * 50
)
@WebServlet(name = "AdminProductServlet", urlPatterns = {"/admin/products"})
public class AdminProductServlet extends HttpServlet {

    @EJB
    private ProductInterface productService;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (!hasAuthorizedAdminSession(session)) {
            resp.sendRedirect(req.getContextPath() + "/admin/login");
            return;
        }

        req.setAttribute("products", productService.getAllProductDisplaysIncludingInactive());
        req.setAttribute("categories", productService.getAllCategories());
        req.getRequestDispatcher("/admin/products.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");

        try {
            if ("activate".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                productService.activateProduct(id);
                resp.sendRedirect(req.getContextPath() + "/admin/products");
                return;
            }

            if ("deactivate".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                productService.deactivateProduct(id);
                resp.sendRedirect(req.getContextPath() + "/admin/products");
                return;
            }

            ProductDTO p;
            if ("add".equals(action)) {
                p = new ProductDTO();
            } else {
                p = productService.getProductById(Integer.parseInt(req.getParameter("id")));
            }

            if (p != null) {
                p.setTitle(req.getParameter("title"));
                p.setDescription(req.getParameter("description"));
                p.setBrand(req.getParameter("brand"));
                p.setModel(req.getParameter("model"));
                p.setWarrantyMonths(Integer.parseInt(req.getParameter("warranty")));

                String priceParam = req.getParameter("price");
                if (priceParam != null && !priceParam.isBlank()) {
                    p.setPrice(Double.parseDouble(priceParam));
                }

                String stockParam = req.getParameter("stock");
                if (stockParam != null && !stockParam.isBlank()) {
                    p.setStock(Integer.parseInt(stockParam));
                }

                String catIdParam = req.getParameter("category_id");
                if (catIdParam != null && !catIdParam.isBlank()) {
                    Integer catId = Integer.parseInt(catIdParam);
                    p.setCategoryName(productService.getCategoryById(catId).getName());
                }

                Part filePart = req.getPart("image");
                if (filePart != null && filePart.getSize() > 0) {
                    String fileName = System.currentTimeMillis() + "_"
                            + filePart.getSubmittedFileName()
                            .replaceAll("[^a-zA-Z0-9\\.\\-]", "_");

                    String deployedPath = getServletContext().getRealPath("/uploads/products");
                    File dir = new File(deployedPath);
                    if (!dir.exists()) dir.mkdirs();

                    File file = new File(dir, fileName);
                    try (InputStream input = filePart.getInputStream()) {
                        Files.copy(input, file.toPath(), StandardCopyOption.REPLACE_EXISTING);
                    }

                    File sourceDir = new File(
                            "F:/BCD/Tech_Mart/techmart-web/src/main/webapp/uploads/products");
                    if (!sourceDir.exists()) sourceDir.mkdirs();
                    Files.copy(file.toPath(),
                            new File(sourceDir, fileName).toPath(),
                            StandardCopyOption.REPLACE_EXISTING);

                    p.setImagePath(fileName);
                }

                if ("add".equals(action)) {
                    productService.addProduct(p);
                } else {
                    productService.updateProduct(p);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        resp.sendRedirect(req.getContextPath() + "/admin/products");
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