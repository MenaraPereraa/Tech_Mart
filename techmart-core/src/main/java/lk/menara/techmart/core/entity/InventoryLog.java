package lk.menara.techmart.core.entity;

import jakarta.persistence.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "inventory_log")
public class InventoryLog {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;

    @Column(name = "change_amount")
    private int changeAmount;

    @Column(name = "reason")
    private String reason;

    @Column(name = "logged_at")
    private LocalDateTime loggedAt;

    // Relationship: Many logs can belong to one product
    @ManyToOne
    @JoinColumn(name = "products_id")
    private Product product;

    public InventoryLog() {
    }

    public InventoryLog(int changeAmount, String reason, LocalDateTime loggedAt, Product product) {
        this.changeAmount = changeAmount;
        this.reason = reason;
        this.loggedAt = loggedAt;
        this.product = product;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getChangeAmount() {
        return changeAmount;
    }

    public void setChangeAmount(int changeAmount) {
        this.changeAmount = changeAmount;
    }

    public String getReason() {
        return reason;
    }

    public void setReason(String reason) {
        this.reason = reason;
    }

    public LocalDateTime getLoggedAt() {
        return loggedAt;
    }

    public void setLoggedAt(LocalDateTime loggedAt) {
        this.loggedAt = loggedAt;
    }

    public Product getProduct() {
        return product;
    }

    public void setProduct(Product product) {
        this.product = product;
    }
}