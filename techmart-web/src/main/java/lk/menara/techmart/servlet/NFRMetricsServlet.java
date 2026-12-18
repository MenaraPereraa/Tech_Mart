package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lk.menara.techmart.ejb.bean.PerformanceMonitorBean;

import java.io.IOException;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/nfr-metrics")
public class NFRMetricsServlet extends HttpServlet {

    @EJB
    private PerformanceMonitorBean performanceMonitor;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        Object role = session != null ? session.getAttribute("role") : null;
        if (session == null || role == null
                || !"ADMIN".equals(role.toString().trim().toUpperCase(java.util.Locale.ROOT))) {
            resp.sendRedirect(req.getContextPath() + "/admin/admin-login.jsp");
            return;
        }

        req.getRequestDispatcher("/admin/nfr-metrics.jsp").forward(req, resp);    }
}