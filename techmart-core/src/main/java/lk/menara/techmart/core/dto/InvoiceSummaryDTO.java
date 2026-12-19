package lk.menara.techmart.core.dto;

import java.math.BigDecimal;
import java.util.List;

public class InvoiceSummaryDTO {
    private final String orderReference;
    private final String transactionId;
    private final List<InvoiceItemDTO> items;
    private final BigDecimal total;

    public InvoiceSummaryDTO(String orderReference, String transactionId,
                             List<InvoiceItemDTO> items, BigDecimal total) {
        this.orderReference = orderReference;
        this.transactionId = transactionId;
        this.items = List.copyOf(items);
        this.total = total;
    }

    public String getOrderReference() {
        return orderReference;
    }

    public String getTransactionId() {
        return transactionId;
    }

    public List<InvoiceItemDTO> getItems() {
        return items;
    }

    public BigDecimal getTotal() {
        return total;
    }
}