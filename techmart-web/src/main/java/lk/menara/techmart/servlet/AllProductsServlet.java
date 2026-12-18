package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lk.menara.techmart.core.dto.ProductDTO;
import lk.menara.techmart.core.service.ProductInterface;

import java.io.IOException;
import java.util.List;

@WebServlet("/all-products")
public class AllProductsServlet extends HttpServlet {

    @EJB
    private ProductInterface productService;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        List<ProductDTO> allProducts = productService.getAllProductDisplays();

        req.setAttribute("products", allProducts);
        req.setAttribute("categories", productService.getAllCategories());

        req.getRequestDispatcher("/all-products.jsp")
                .forward(req, resp);
    }
}