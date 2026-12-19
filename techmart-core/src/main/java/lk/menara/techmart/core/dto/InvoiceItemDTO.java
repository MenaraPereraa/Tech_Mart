package lk.menara.techmart.core.dto;

import java.math.BigDecimal;

public class InvoiceItemDTO {
    private final String name;
    private final Integer quantity;
    private final BigDecimal total;

    public InvoiceItemDTO(String name, Integer quantity, BigDecimal total) {
        this.name = name;
        this.quantity = quantity;
        this.total = total;
    }

    public String getName() {
        return name;
    }

    public Integer getQuantity() {
        return quantity;
    }

    public BigDecimal getTotal() {
        return total;
    }
}