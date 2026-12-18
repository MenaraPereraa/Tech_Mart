package lk.menara.techmart.servlet;


import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lk.menara.techmart.core.dto.DashboardStatsDTO;
import lk.menara.techmart.core.entity.Staff;
import lk.menara.techmart.core.service.DashboardServiceInterface;
import lk.menara.techmart.core.service.WarehouseServiceInterface;
import lk.menara.techmart.ejb.bean.PerformanceMonitorBean;

import java.io.IOException;
import java.util.Locale;

@WebServlet(name = "AdminDashboardServlet", urlPatterns = {"/admin/dashboard"})
public class AdminDashboardServlet extends HttpServlet {

    @EJB
    private DashboardServiceInterface dashboardService;

    @EJB
    private PerformanceMonitorBean performanceMonitor;

    @EJB
    private WarehouseServiceInterface warehouseService;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String role = getNormalizedRole(session);
        if (session == null || !isDashboardRole(role)) {
            response.sendRedirect(request.getContextPath() + "/admin/admin-login.jsp");
            return;
        }

        DashboardStatsDTO stats = dashboardService.getDashboardStats(role);
        request.setAttribute("dashboardStats", stats);

        if ("ADMIN".equals(role) || "WAREHOUSE_ADMIN".equals(role)) {
            request.setAttribute("recentMovements", warehouseService.getRecentStockMovements(5));
        }

        if ("ADMIN".equals(role)) {
            request.setAttribute("avgResponseTime", performanceMonitor.getAverageResponseTimeMs());
            request.setAttribute("uptime", performanceMonitor.getUptime());
            request.setAttribute("usedMemory", performanceMonitor.getUsedMemoryMB());
            request.setAttribute("totalMemory", performanceMonitor.getTotalMemoryMB());
            request.setAttribute("archStatus", performanceMonitor.getArchitectureStatus());

            double totalMem = performanceMonitor.getTotalMemoryMB();
            double memPercent = (totalMem > 0) ? (performanceMonitor.getUsedMemoryMB() / totalMem) * 100 : 0;
            request.setAttribute("memPercent", String.format(Locale.ROOT, "%.1f", memPercent));
        }

        request.getRequestDispatcher("/admin/dashboard.jsp").forward(request, response);
    }

    private boolean isDashboardRole(String role) {
        return "ADMIN".equals(role) || "SELLER".equals(role) || "WAREHOUSE_ADMIN".equals(role);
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