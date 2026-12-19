package lk.menara.techmart.servlet;


import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lk.menara.techmart.core.dto.DashboardStatsDTO;
import lk.menara.techmart.core.dto.RecentStockMovementDTO;
import lk.menara.techmart.core.dto.StockMovementCountsDTO;
import lk.menara.techmart.core.entity.Staff;
import lk.menara.techmart.core.entity.StockMovement;
import lk.menara.techmart.core.service.DashboardServiceInterface;
import lk.menara.techmart.core.service.WarehouseServiceInterface;
import lk.menara.techmart.ejb.bean.PerformanceMonitorBean;
import com.google.gson.Gson;

import java.io.IOException;
import java.util.Collections;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

@WebServlet(name = "AdminDashboardServlet", urlPatterns = {"/admin/dashboard"})
public class AdminDashboardServlet extends HttpServlet {
    private static final Gson GSON = new Gson();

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
        if (stats == null) {
            stats = new DashboardStatsDTO();
        }
        request.setAttribute("dashboardRole", role);
        request.setAttribute("dashboardStats", stats);
        if ("SELLER".equals(role)) {
            request.setAttribute("recentOrders",
                    stats.getRecentOrders() == null ? Collections.emptyList() : stats.getRecentOrders());
            request.setAttribute("sellerStatusLabelsJson", GSON.toJson(
                    stats.getOrderStatusLabels() == null ? Collections.emptyList() : stats.getOrderStatusLabels()));
            request.setAttribute("sellerStatusCountsJson", GSON.toJson(
                    stats.getOrderStatusCounts() == null ? Collections.emptyList() : stats.getOrderStatusCounts()));
            request.setAttribute("sellerRevenueLabelsJson", GSON.toJson(
                    stats.getRevenueTrendLabels() == null ? Collections.emptyList() : stats.getRevenueTrendLabels()));
            request.setAttribute("sellerRevenueValuesJson", GSON.toJson(
                    stats.getRevenueTrendValues() == null ? Collections.emptyList() : stats.getRevenueTrendValues()));
        }

        if ("WAREHOUSE_ADMIN".equals(role)) {
            List<StockMovement> recentMovements = warehouseService.getRecentStockMovements(5);
            request.setAttribute("recentMovements", mapRecentMovements(recentMovements));
            StockMovementCountsDTO movementCounts = warehouseService.getStockMovementCounts();
            if (movementCounts == null) {
                movementCounts = new StockMovementCountsDTO();
            }
            request.setAttribute("movementCounts", movementCounts);
            request.setAttribute("movementCountsJson", GSON.toJson(new long[]{
                    movementCounts.getInCount(), movementCounts.getOutCount(), movementCounts.getLogCount()
            }));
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

    private List<RecentStockMovementDTO> mapRecentMovements(List<StockMovement> movements) {
        if (movements == null || movements.isEmpty()) return Collections.emptyList();

        List<RecentStockMovementDTO> result = new ArrayList<>(movements.size());
        for (StockMovement movement : movements) {
            if (movement == null) continue;

            RecentStockMovementDTO dto = new RecentStockMovementDTO();
            dto.setTimestamp(movement.getTimestamp() == null
                    ? "" : movement.getTimestamp().format(
                    java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm", Locale.ROOT)));
            dto.setWarehouseName(movement.getWarehouse() == null
                    ? "" : safeText(movement.getWarehouse().getName(), ""));
            dto.setType(formatMovementType(movement.getType()));
            dto.setRemarks(safeText(movement.getRemarks(), ""));
            if (dto.getTimestamp().isEmpty() && dto.getWarehouseName().isEmpty()
                    && dto.getType().isEmpty() && dto.getRemarks().isEmpty()) {
                continue;
            }
            result.add(dto);
        }
        return result;
    }

    private String formatMovementType(String type) {
        if (type == null || type.isBlank()) return "";
        return switch (type.trim().toUpperCase(Locale.ROOT)) {
            case "IN" -> "Inbound";
            case "OUT" -> "Outbound";
            case "LOG" -> "Log";
            default -> toTitleCase(type.trim().replace('_', ' '));
        };
    }

    private String toTitleCase(String value) {
        String[] words = value.toLowerCase(Locale.ROOT).split("\\s+");
        StringBuilder result = new StringBuilder();
        for (String word : words) {
            if (word.isEmpty()) continue;
            if (!result.isEmpty()) result.append(' ');
            result.append(word.substring(0, 1).toUpperCase(Locale.ROOT)).append(word.substring(1));
        }
        return result.toString();
    }

    private String safeText(String value, String fallback) {
        return value == null || value.trim().isEmpty() ? fallback : value.trim();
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