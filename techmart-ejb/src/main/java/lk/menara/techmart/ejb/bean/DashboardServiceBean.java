package lk.menara.techmart.ejb.bean;

import jakarta.ejb.Stateless;
import jakarta.interceptor.Interceptors;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.dto.DashboardStatsDTO;
import lk.menara.techmart.core.service.DashboardServiceInterface;
import lk.menara.techmart.ejb.interceptor.PerformanceInterceptor;

@Stateless
@Interceptors(PerformanceInterceptor.class)
public class DashboardServiceBean implements DashboardServiceInterface {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @Override
    public DashboardStatsDTO getDashboardStats() {
        long totalProducts = (long) em.createQuery(
                "SELECT COUNT(p) FROM Product p").getSingleResult();

        long totalOrders = (long) em.createQuery(
                "SELECT COUNT(o) FROM Order o").getSingleResult();

        long lowStockItems = (long) em.createQuery(
                "SELECT COUNT(p) FROM Product p WHERE p.stock < 10").getSingleResult();

        Double revenue = (Double) em.createQuery(
                "SELECT SUM(o.quantity * o.product.price) FROM Order o WHERE o.status = 'COMPLETED'"
        ).getSingleResult();
        double totalRevenue = revenue != null ? revenue : 0.0;

        long pendingOrders = (long) em.createQuery(
                "SELECT COUNT(o) FROM Order o WHERE o.status = 'PENDING'"
        ).getSingleResult();

        long processingOrders = (long) em.createQuery(
                "SELECT COUNT(o) FROM Order o WHERE o.status = 'PROCESSING'"
        ).getSingleResult();

        long completedOrders = (long) em.createQuery(
                "SELECT COUNT(o) FROM Order o WHERE o.status = 'COMPLETED'"
        ).getSingleResult();

        return new DashboardStatsDTO(totalProducts, totalOrders, lowStockItems,
                totalRevenue, pendingOrders, completedOrders, processingOrders);
    }
}