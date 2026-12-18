package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.menara.techmart.core.service.StaffServiceInterface;

import java.io.IOException;
import java.util.Locale;

@WebServlet(name = "StaffManagementServlet", urlPatterns = {"/admin/staff"})
public class StaffManagementServlet extends HttpServlet {

    @EJB
    private StaffServiceInterface staffService;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        Object role = session != null ? session.getAttribute("role") : null;
        if (session == null || role == null
                || !"ADMIN".equals(role.toString().trim().toUpperCase(Locale.ROOT))) {
            resp.sendRedirect(req.getContextPath() + "/admin/admin-login.jsp");
            return;
        }

        req.setAttribute("staffAccounts", staffService.getAllStaff());
        req.getRequestDispatcher("/admin/staff.jsp").forward(req, resp);
    }
}
