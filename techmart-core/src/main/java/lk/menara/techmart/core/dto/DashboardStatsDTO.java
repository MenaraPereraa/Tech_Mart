package lk.menara.techmart.core.dto;

import java.io.Serializable;

public class DashboardStatsDTO implements Serializable {

    private long totalProducts;
    private long totalOrders;
    private long lowStockItems;
    private double totalRevenue;
    private long pendingOrders;
    private long completedOrders;
    private long processingOrders;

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
}