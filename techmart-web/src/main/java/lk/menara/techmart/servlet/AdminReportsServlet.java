package lk.menara.techmart.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.menara.techmart.core.entity.Staff;

import java.io.IOException;
import java.util.Locale;

@WebServlet(name = "AdminReportsServlet", urlPatterns = {"/admin/reports"})
public class AdminReportsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String role = getNormalizedRole(request.getSession(false));
        if (!"ADMIN".equals(role) && !"SELLER".equals(role) && !"WAREHOUSE_ADMIN".equals(role)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        request.setAttribute("reportRole", role);
        request.getRequestDispatcher("/admin/reports.jsp").forward(request, response);
    }

    private String getNormalizedRole(HttpSession session) {
        if (session == null) return "";
        Object staffUser = session.getAttribute("staffUser");
        if (staffUser instanceof Staff staff && staff.getRole() != null
                && staff.getRole().getRoleName() != null) {
            return staff.getRole().getRoleName().trim().toUpperCase(Locale.ROOT);
        }
        Object role = session.getAttribute("role");
        return role == null ? "" : role.toString().trim().toUpperCase(Locale.ROOT);
    }
}
