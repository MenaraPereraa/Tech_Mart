package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.menara.techmart.core.entity.Staff;
import lk.menara.techmart.core.service.StaffServiceInterface;

import java.io.IOException;

@WebServlet(name = "StaffLoginServlet", urlPatterns = {"/admin/login"})
public class StaffLoginServlet extends HttpServlet {

    @EJB
    private StaffServiceInterface staffService;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);

        if (session != null && session.getAttribute("staffUser") != null) {
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
            return;
        }

        req.getRequestDispatcher("/admin/admin-login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");

        Staff staff = staffService.authenticate(username, password);

        if (staff != null) {
            HttpSession session = req.getSession(true);
            session.setAttribute("staffUser", staff);


            resp.sendRedirect(req.getContextPath() + "/admin/dashboard");

        } else {
            req.setAttribute("errorMessage", "Invalid username or password. Please try again.");
            req.getRequestDispatcher("/admin/admin-login.jsp").forward(req, resp);
        }
    }
}