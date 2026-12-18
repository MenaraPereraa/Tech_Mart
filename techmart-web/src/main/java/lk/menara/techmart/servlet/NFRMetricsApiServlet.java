package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lk.menara.techmart.ejb.bean.PerformanceMonitorBean;

import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/api/nfr-metrics")
public class NFRMetricsApiServlet extends HttpServlet {

    @EJB
    private PerformanceMonitorBean performanceMonitor;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        Object role = session != null ? session.getAttribute("role") : null;
        if (session == null || role == null
                || !"ADMIN".equals(role.toString().trim().toUpperCase(java.util.Locale.ROOT))) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Admin access required");
            return;
        }

        double usedHeap = performanceMonitor.getHeapMemoryUsageMB();
        double maxHeap  = performanceMonitor.getMaxHeapMemoryMB();
        double heapPct  = maxHeap > 0 ? (usedHeap / maxHeap) * 100.0 : 0.0;
        double cpuUsage = performanceMonitor.getCpuUsage();
        int    threads  = performanceMonitor.getActiveThreadCount();
        int    peak     = performanceMonitor.getPeakThreadCount();
        double avgResp  = performanceMonitor.getAverageResponseTimeMs();

        String json = String.format(
                "{" +
                        "\"cpuUsage\":%.2f," +
                        "\"activeThreads\":%d," +
                        "\"peakThreads\":%d," +
                        "\"usedHeap\":%.2f," +
                        "\"maxHeap\":%.2f," +
                        "\"heapPercent\":%.2f," +
                        "\"avgResponseTime\":%.2f" +
                        "}",
                cpuUsage, threads, peak, usedHeap, maxHeap, heapPct, avgResp
        );

        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        resp.setHeader("Cache-Control", "no-cache");

        PrintWriter out = resp.getWriter();
        out.print(json);
        out.flush();
    }
}