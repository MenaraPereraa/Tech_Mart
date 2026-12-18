package lk.menara.techmart.core.entity;

import jakarta.persistence.*;
import java.io.Serializable;
import java.util.Date;
import java.util.UUID;

@Entity
@Table(name = "warehouse_stock", uniqueConstraints = @UniqueConstraint(name = "uq_warehouse_stock_batch_code", columnNames = "batch_code"))
public class WarehouseStock implements Serializable {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "batch_code", nullable = false, unique = true, length = 100)
    private String batchCode;

    @Column(nullable = false)
    private Integer stock;

    @Column(name = "cost_price")
    private Double costPrice;

    @Column(name = "selling_price", nullable = false)
    private Double sellingPrice;

    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "added_date")
    private Date addedDate;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "products_id", nullable = false)
    private Product product;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "warehouses_id", nullable = false)
    private Warehouse warehouse;

    @PrePersist
    @PreUpdate
    protected void ensureBatchCodeAndDate() {
        if (batchCode == null || batchCode.trim().isEmpty()) {
            batchCode = "BAT-" + UUID.randomUUID().toString().replace("-", "").toUpperCase();
        } else {
            batchCode = batchCode.trim();
        }
        if (addedDate == null) {
            addedDate = new Date();
        }
    }

    public WarehouseStock() {}

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public String getBatchCode() { return batchCode; }
    public void setBatchCode(String batchCode) { this.batchCode = batchCode; }

    public Integer getStock() { return stock; }
    public void setStock(Integer stock) { this.stock = stock; }

    public Double getCostPrice() { return costPrice; }
    public void setCostPrice(Double costPrice) { this.costPrice = costPrice; }

    public Double getSellingPrice() { return sellingPrice; }
    public void setSellingPrice(Double sellingPrice) { this.sellingPrice = sellingPrice; }

    public Date getAddedDate() { return addedDate; }
    public void setAddedDate(Date addedDate) { this.addedDate = addedDate; }

    public Product getProduct() { return product; }

    public void setProduct(Product product) {
        this.product = product;
    }

    public Warehouse getWarehouse() { return warehouse; }
    public void setWarehouse(Warehouse warehouse) { this.warehouse = warehouse; }
}