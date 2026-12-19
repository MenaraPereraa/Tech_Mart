package lk.menara.techmart.core.dto;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

public class DashboardStatsDTO implements Serializable {

    private long totalProducts;
    private long totalOrders;
    private long lowStockItems;
    private double totalRevenue;
    private long pendingOrders;
    private long completedOrders;
    private long processingOrders;
    private long totalUsers;
    private long totalStaff;
    private long activeWarehouses;
    private long stockBatches;
    private long totalStock;
    private List<String> orderStatusLabels = new ArrayList<>();
    private List<Long> orderStatusCounts = new ArrayList<>();
    private List<String> revenueTrendLabels = new ArrayList<>();
    private List<Double> revenueTrendValues = new ArrayList<>();
    private List<OrderDTO> recentOrders = new ArrayList<>();

    public DashboardStatsDTO() {}

    public DashboardStatsDTO(long totalProducts, long totalOrders, long lowStockItems,
                             double totalRevenue, long pendingOrders,
                             long completedOrders, long processingOrders) {
        this.totalProducts    = totalProducts;
        this.totalOrders      = totalOrders;
        this.lowStockItems    = lowStockItems;
        this.totalRevenue     = totalRevenue;
        this.pendingOrders    = pendingOrders;
        this.completedOrders  = completedOrders;
        this.processingOrders = processingOrders;
    }

    public long getTotalProducts()    { return totalProducts; }
    public void setTotalProducts(long totalProducts) { this.totalProducts = totalProducts; }

    public long getTotalOrders()      { return totalOrders; }
    public void setTotalOrders(long totalOrders) { this.totalOrders = totalOrders; }

    public long getLowStockItems()    { return lowStockItems; }
    public void setLowStockItems(long lowStockItems) { this.lowStockItems = lowStockItems; }

    public double getTotalRevenue()   { return totalRevenue; }
    public void setTotalRevenue(double totalRevenue) { this.totalRevenue = totalRevenue; }

    public long getPendingOrders()    { return pendingOrders; }
    public void setPendingOrders(long pendingOrders) { this.pendingOrders = pendingOrders; }

    public long getCompletedOrders()  { return completedOrders; }
    public void setCompletedOrders(long completedOrders) { this.completedOrders = completedOrders; }

    public long getProcessingOrders() { return processingOrders; }
    public void setProcessingOrders(long processingOrders) { this.processingOrders = processingOrders; }

    public long getTotalUsers() { return totalUsers; }
    public void setTotalUsers(long totalUsers) { this.totalUsers = totalUsers; }

    public long getTotalStaff() { return totalStaff; }
    public void setTotalStaff(long totalStaff) { this.totalStaff = totalStaff; }

    public long getActiveWarehouses() { return activeWarehouses; }
    public void setActiveWarehouses(long activeWarehouses) { this.activeWarehouses = activeWarehouses; }

    public long getStockBatches() { return stockBatches; }
    public void setStockBatches(long stockBatches) { this.stockBatches = stockBatches; }

    public long getTotalStock() { return totalStock; }
    public void setTotalStock(long totalStock) { this.totalStock = totalStock; }

    public List<String> getOrderStatusLabels() { return orderStatusLabels; }
    public void setOrderStatusLabels(List<String> orderStatusLabels) { this.orderStatusLabels = orderStatusLabels; }

    public List<Long> getOrderStatusCounts() { return orderStatusCounts; }
    public void setOrderStatusCounts(List<Long> orderStatusCounts) { this.orderStatusCounts = orderStatusCounts; }

    public List<String> getRevenueTrendLabels() { return revenueTrendLabels; }
    public void setRevenueTrendLabels(List<String> revenueTrendLabels) { this.revenueTrendLabels = revenueTrendLabels; }

    public List<Double> getRevenueTrendValues() { return revenueTrendValues; }
    public void setRevenueTrendValues(List<Double> revenueTrendValues) { this.revenueTrendValues = revenueTrendValues; }

    public List<OrderDTO> getRecentOrders() { return recentOrders; }
    public void setRecentOrders(List<OrderDTO> recentOrders) { this.recentOrders = recentOrders; }
}