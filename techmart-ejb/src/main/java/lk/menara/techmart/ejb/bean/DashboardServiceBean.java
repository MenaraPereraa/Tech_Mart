package lk.menara.techmart.ejb.bean;

import jakarta.ejb.Stateless;
import jakarta.interceptor.Interceptors;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.dto.DashboardStatsDTO;
import lk.menara.techmart.core.dto.OrderDTO;
import lk.menara.techmart.core.entity.Order;
import lk.menara.techmart.core.service.DashboardServiceInterface;
import lk.menara.techmart.ejb.interceptor.PerformanceInterceptor;

import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.TreeMap;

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
            if ("ADMIN".equals(normalizedRole)) {
                stats.setTotalRevenue(sumRevenue());
            }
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
        if ("SELLER".equals(normalizedRole)) {
            populateSellerDashboard(stats);
            stats.setTotalRevenue(sumEligibleOrderRevenue());
        }
        return stats;
    }

    private void populateSellerDashboard(DashboardStatsDTO stats) {
        List<Order> orders = em.createQuery(
                        "SELECT o FROM Order o LEFT JOIN FETCH o.product",
                        Order.class)
                .getResultList();
        orders.sort(Comparator
                .comparing(Order::getCreatedAt, Comparator.nullsLast(Comparator.reverseOrder()))
                .thenComparing(Order::getId, Comparator.nullsLast(Comparator.reverseOrder())));

        Map<String, Long> statusCounts = new TreeMap<>();
        YearMonth currentMonth = YearMonth.now();
        Map<YearMonth, Double> monthlyRevenue = new TreeMap<>();
        for (int offset = 5; offset >= 0; offset--) {
            monthlyRevenue.put(currentMonth.minusMonths(offset), 0.0);
        }

        List<OrderDTO> recentOrders = new ArrayList<>();
        for (Order order : orders) {
            String status = normalizeStatus(order.getStatus());
            statusCounts.merge(status, 1L, Long::sum);

            if (recentOrders.size() < 5) {
                OrderDTO dto = new OrderDTO();
                dto.setId(order.getId());
                dto.setCreatedAt(order.getCreatedAt());
                dto.setProductName(order.getProduct() == null ? "Unknown product" : order.getProduct().getTitle());
                dto.setQuantity(order.getQuantity());
                dto.setCustomerName(order.getCustomerName());
                dto.setTotalAmount(orderTotal(order));
                dto.setStatus(status);
                recentOrders.add(dto);
            }

            if (isRevenueOrderStatus(status) && order.getCreatedAt() != null
                    && order.getProduct() != null && order.getProduct().getPrice() != null
                    && order.getQuantity() != null) {
                YearMonth month = YearMonth.from(order.getCreatedAt());
                if (monthlyRevenue.containsKey(month)) {
                    monthlyRevenue.merge(month,
                            order.getProduct().getPrice() * order.getQuantity(), Double::sum);
                }
            }
        }

        stats.setOrderStatusLabels(new ArrayList<>(statusCounts.keySet()));
        stats.setOrderStatusCounts(new ArrayList<>(statusCounts.values()));
        DateTimeFormatter monthFormatter = DateTimeFormatter.ofPattern("MMM yyyy", Locale.ENGLISH);
        List<String> revenueLabels = new ArrayList<>();
        List<Double> revenueValues = new ArrayList<>();
        for (Map.Entry<YearMonth, Double> entry : monthlyRevenue.entrySet()) {
            revenueLabels.add(entry.getKey().atDay(1).format(monthFormatter));
            revenueValues.add(entry.getValue());
        }
        stats.setRevenueTrendLabels(revenueLabels);
        stats.setRevenueTrendValues(revenueValues);
        stats.setRecentOrders(recentOrders);
    }

    private String normalizeStatus(String status) {
        return status == null || status.trim().isEmpty()
                ? "UNKNOWN" : status.trim().toUpperCase(Locale.ROOT).replace(' ', '_');
    }

    private boolean isRevenueOrderStatus(String status) {
        return "PAID".equals(status) || "COMPLETED".equals(status) || "DELIVERED".equals(status);
    }

    private double orderTotal(Order order) {
        if (order.getProduct() == null || order.getProduct().getPrice() == null
                || order.getQuantity() == null) {
            return 0.0;
        }
        return order.getProduct().getPrice() * order.getQuantity();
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

    private double sumEligibleOrderRevenue() {
        Number revenue = em.createQuery(
                        "SELECT COALESCE(SUM(o.quantity * o.product.price), 0) FROM Order o " +
                                "WHERE UPPER(TRIM(o.status)) = 'PAID' " +
                                "OR UPPER(TRIM(o.status)) = 'COMPLETED' " +
                                "OR UPPER(TRIM(o.status)) = 'DELIVERED'",
                        Number.class)
                .getSingleResult();
        return revenue.doubleValue();
    }
}