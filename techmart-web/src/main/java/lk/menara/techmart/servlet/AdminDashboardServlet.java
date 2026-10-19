package lk.menara.techmart.servlet;


import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lk.menara.techmart.core.dto.DashboardStatsDTO;
import lk.menara.techmart.core.service.DashboardServiceInterface;
import lk.menara.techmart.ejb.bean.PerformanceMonitorBean;

import java.io.IOException;

@WebServlet(name = "AdminDashboardServlet", urlPatterns = {"/admin/dashboard"})
public class AdminDashboardServlet extends HttpServlet {

    @EJB
    private DashboardServiceInterface dashboardService;

    @EJB
    private PerformanceMonitorBean performanceMonitor;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

        DashboardStatsDTO stats = dashboardService.getDashboardStats();
        request.setAttribute("dashboardStats", stats);

        double avgTime = performanceMonitor.getAverageResponseTimeMs();
        request.setAttribute("avgResponseTime", avgTime);

        request.setAttribute("uptime", performanceMonitor.getUptime());
        request.setAttribute("usedMemory", performanceMonitor.getUsedMemoryMB());
        request.setAttribute("totalMemory", performanceMonitor.getTotalMemoryMB());
        request.setAttribute("archStatus", performanceMonitor.getArchitectureStatus());

        double totalMem = performanceMonitor.getTotalMemoryMB();
        double memPercent = (totalMem > 0) ? (performanceMonitor.getUsedMemoryMB() / totalMem) * 100 : 0;
        request.setAttribute("memPercent", String.format("%.1f", memPercent));

        request.getRequestDispatcher("/admin/dashboard.jsp").forward(request, response);
    }
}