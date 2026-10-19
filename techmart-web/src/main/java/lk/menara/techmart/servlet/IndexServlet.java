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
import java.util.stream.Collectors;

@WebServlet("/index")
public class IndexServlet extends HttpServlet {

    @EJB
    private ProductInterface productService;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String view = req.getParameter("view");

        List<ProductDTO> allProducts = productService.getAllProductDisplays();

        if (allProducts != null) {
            System.out.println("DEBUG: Number of active products received: " + allProducts.size());
        }

        if ("all".equals(view)) {
            req.setAttribute("products", allProducts);
            req.setAttribute("showAll", true);
        } else {
            List<ProductDTO> limitedProducts = allProducts.stream()
                    .limit(4)
                    .collect(Collectors.toList());
            req.setAttribute("products", limitedProducts);
            req.setAttribute("showAll", false);
        }

        req.getRequestDispatcher("/index.jsp").forward(req, resp);
    }
}