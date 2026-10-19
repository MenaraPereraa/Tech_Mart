package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lk.menara.techmart.core.entity.Product;
import lk.menara.techmart.core.service.ProductInterface;

import java.io.IOException;

@WebServlet(name = "SingleProductView", urlPatterns = {"/product-detail"})
public class SingleProductView extends HttpServlet {

    @EJB
    private ProductInterface productService;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String productIdStr = req.getParameter("id");

        if (productIdStr == null || productIdStr.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/all-products");
            return;
        }

        try {
            int productId = Integer.parseInt(productIdStr);
            Product product = productService.getProductEntityById(productId);

            if (product == null) {
                resp.sendRedirect(req.getContextPath() + "/all-products");
                return;
            }

            req.setAttribute("product", product);
            req.getRequestDispatcher("/single-product.jsp").forward(req, resp);

        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/all-products");
        }
    }
}