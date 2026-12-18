package lk.menara.techmart.ejb.bean;

import jakarta.ejb.Stateless;
import jakarta.interceptor.Interceptors;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.dto.DashboardStatsDTO;
import lk.menara.techmart.core.service.DashboardServiceInterface;
import lk.menara.techmart.ejb.interceptor.PerformanceInterceptor;

import java.util.Locale;

@Stateless
@Interceptors(PerformanceInterceptor.class)
public class DashboardServiceBean implements DashboardServiceInterface {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @Override
    public DashboardStatsDTO getDashboardStats() {
        return getDashboardStats("ADMIN");
    }

    @Override
    public DashboardStatsDTO getDashboardStats(String role) {
        String normalizedRole = role == null ? "" : role.trim().toUpperCase(Locale.ROOT);
        DashboardStatsDTO stats = new DashboardStatsDTO();

        if ("ADMIN".equals(normalizedRole) || "SELLER".equals(normalizedRole)) {
            stats.setTotalProducts(count("SELECT COUNT(p) FROM Product p"));
            stats.setTotalOrders(count("SELECT COUNT(o) FROM Order o"));
            stats.setTotalRevenue(sumRevenue());
        }

        if ("ADMIN".equals(normalizedRole) || "WAREHOUSE_ADMIN".equals(normalizedRole)) {
            stats.setLowStockItems(count("SELECT COUNT(p) FROM Product p WHERE p.stock < 10"));
            stats.setActiveWarehouses(count(
                    "SELECT COUNT(w) FROM Warehouse w WHERE w.isActive = true"));
            stats.setStockBatches(count("SELECT COUNT(ws) FROM WarehouseStock ws"));
            Number stockTotal = em.createQuery(
                            "SELECT COALESCE(SUM(ws.stock), 0) FROM WarehouseStock ws", Number.class)
                    .getSingleResult();
            stats.setTotalStock(stockTotal.longValue());
        }

        if ("ADMIN".equals(normalizedRole)) {
            stats.setTotalUsers(count("SELECT COUNT(u) FROM User u"));
            stats.setTotalStaff(count("SELECT COUNT(s) FROM Staff s"));
            stats.setPendingOrders(count(
                    "SELECT COUNT(o) FROM Order o WHERE UPPER(TRIM(o.status)) = 'PENDING'"));
            stats.setProcessingOrders(count(
                    "SELECT COUNT(o) FROM Order o WHERE UPPER(TRIM(o.status)) = 'PROCESSING'"));
            stats.setCompletedOrders(count(
                    "SELECT COUNT(o) FROM Order o WHERE UPPER(TRIM(o.status)) = 'COMPLETED'"));
        }
        return stats;
    }

    private long count(String jpql) {
        return ((Number) em.createQuery(jpql).getSingleResult()).longValue();
    }

    private double sumRevenue() {
        Number revenue = em.createQuery(
                        "SELECT COALESCE(SUM(o.quantity * o.product.price), 0) FROM Order o " +
                                "WHERE UPPER(TRIM(o.status)) = 'COMPLETED'", Number.class)
                .getSingleResult();
        return revenue.doubleValue();
    }
}