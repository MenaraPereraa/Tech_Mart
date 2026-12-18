package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.menara.techmart.core.entity.CartItem;
import lk.menara.techmart.core.entity.Product;
import lk.menara.techmart.core.entity.User;
import lk.menara.techmart.ejb.bean.CartBean;
import lk.menara.techmart.ejb.bean.UserServiceBean;

import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    @EJB
    private UserServiceBean userService;

    @Inject
    private CartBean cartBean;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.sendRedirect(req.getContextPath() + "/SignIn.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = req.getParameter("email");
        String password = req.getParameter("password");

        if (email == null || email.isBlank() || password == null || password.isBlank()) {
            req.getSession().setAttribute("error", "Email and Password are required.");
            resp.sendRedirect(req.getContextPath() + "/SignIn.jsp");
            return;
        }

        try {
            User user = userService.login(email, password);
            if (user != null) {
                HttpSession session = req.getSession(true);
                session.removeAttribute("cartBean");

                session.setAttribute("user", user);
                session.setAttribute("username", user.getUsername());

                String role = user.getRole() != null && user.getRole().getRoleName() != null
                        ? user.getRole().getRoleName().trim().toUpperCase(java.util.Locale.ROOT)
                        : "BUYER";
                session.setAttribute("role", role);
                session.removeAttribute("staffUser");

                List<CartItem> dbCartItems = userService.getDbCartItems(user.getId());
                if (dbCartItems != null) {
                    cartBean.loadCartFromDatabaseList(dbCartItems);
                }

                if ("ADMIN".equals(role)) {
                    resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/index");
                }
            } else {
                req.getSession().setAttribute("error", "Invalid email or password.");
                resp.sendRedirect(req.getContextPath() + "/SignIn.jsp");
            }
        } catch (Exception e) {
            getServletContext().log("Error during login", e);
            req.getSession().setAttribute("error", "An internal error occurred.");
            resp.sendRedirect(req.getContextPath() + "/SignIn.jsp");
        }
    }
}