package lk.menara.techmart.servlet;

import com.google.gson.Gson;
import jakarta.ejb.EJB;
import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.menara.techmart.core.entity.Product;
import lk.menara.techmart.core.entity.User;
import lk.menara.techmart.core.service.ProductInterface;
import lk.menara.techmart.ejb.bean.CartBean;
import lk.menara.techmart.ejb.bean.UserServiceBean;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/CartServlet")
public class CartServlet extends HttpServlet {
    @EJB
    private ProductInterface productService;
    @Inject
    private CartBean cartBean;
    @EJB
    private UserServiceBean userService;
    private final Gson gson = new Gson();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        doGet(req, res);
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        Object role = session != null ? session.getAttribute("role") : null;
        if (session == null || session.getAttribute("user") == null
                || role == null || !"BUYER".equals(role.toString().trim().toUpperCase(java.util.Locale.ROOT))) {
            res.sendRedirect(req.getContextPath() + "/SignIn.jsp");
            return;
        }

        String action = req.getParameter("action");
        if (action != null) action = action.trim();

        if ("view".equals(action)) {
            session.setAttribute("cartItemsList", cartBean.getCartItems());
            session.setAttribute("cartTotalItems", cartBean.getTotalItems());
            session.setAttribute("cartTotalPrice", cartBean.getTotalPrice());
            req.getRequestDispatcher("/cart.jsp").forward(req, res);
            return;
        }

        res.setContentType("application/json;charset=UTF-8");
        res.setCharacterEncoding("UTF-8");

        String productIdStr = req.getParameter("productId");
        User user = (User) session.getAttribute("user");
        Map<String, Object> responseMap = new HashMap<>();

        try {
            if ("add".equals(action)) {
                int productId = Integer.parseInt(productIdStr);
                int qty = 1;
                try {
                    qty = Integer.parseInt(req.getParameter("qty"));
                } catch (Exception ignored) {}

                Product product = productService.getProductEntityById(productId);
                if (product == null) {
                    responseMap.put("success", false);
                    responseMap.put("message", "Product not found");
                } else {
                    cartBean.mergeItem(product, qty);
                    if (user != null) {
                        Integer currentQty = cartBean.getCartItems().get(product);
                        if (currentQty != null) {
                            userService.saveOrUpdateCartItem(user.getId(), productId, currentQty);
                        }
                    }
                    session.setAttribute("cartTotalItems", cartBean.getTotalItems());
                    responseMap.put("success", true);
                    responseMap.put("message", "Added to cart!");
                    responseMap.put("cartTotal", cartBean.getTotalItems());
                }
            } else if ("update".equals(action)) {
                int productId = Integer.parseInt(productIdStr);
                int qty = Integer.parseInt(req.getParameter("qty"));
                cartBean.updateQuantity(productId, qty);
                if (user != null) userService.saveOrUpdateCartItem(user.getId(), productId, qty);

                responseMap.put("success", true);
                responseMap.put("message", "Quantity updated");
                responseMap.put("cartTotal", cartBean.getTotalItems());
                responseMap.put("totalPrice", cartBean.getTotalPrice());
            } else if ("remove".equals(action)) {
                int productId = Integer.parseInt(productIdStr);
                cartBean.removeItem(productId);
                if (user != null) userService.removeDbCartItem(user.getId(), productId);
                responseMap.put("success", true);
                responseMap.put("message", "Item removed from cart");
                responseMap.put("cartTotal", cartBean.getTotalItems());
                responseMap.put("totalPrice", cartBean.getTotalPrice());
            } else if ("clear".equals(action)) {
                cartBean.checkout();
                if (user != null) userService.clearDbCart(user.getId());
                responseMap.put("success", true);
                responseMap.put("message", "Cart cleared");
                responseMap.put("cartTotal", 0);
            } else {
                responseMap.put("success", false);
                responseMap.put("message", "Invalid action");
            }
        } catch (Exception e) {
            responseMap.put("success", false);
            responseMap.put("message", e.getMessage());
        }
        res.getWriter().write(gson.toJson(responseMap));
        res.getWriter().flush();
    }
}