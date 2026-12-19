package lk.menara.techmart.ejb.bean;

import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.entity.InventoryLog;
import lk.menara.techmart.core.entity.Product;
import lk.menara.techmart.core.entity.StockMovement;
import lk.menara.techmart.core.entity.WarehouseStock;
import lk.menara.techmart.core.service.StockServiceInterface;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Stateless
public class StockService implements StockServiceInterface {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @Override
    public void addStockBatch(WarehouseStock stock) {
        if (stock.getBatchCode() == null || stock.getBatchCode().trim().isEmpty()) {
            stock.setBatchCode("BAT-" + UUID.randomUUID().toString().replace("-", "").toUpperCase());
        } else {
            stock.setBatchCode(stock.getBatchCode().trim());
        }

        em.persist(stock);
        em.flush();

        Product product = em.find(Product.class, stock.getProduct().getId());
        if (product != null) {
            int currentQty = product.getStock() == null ? 0 : product.getStock();
            product.setStock(currentQty + stock.getStock());
            em.merge(product);

            em.persist(new InventoryLog(stock.getStock(),
                    "INBOUND GRN " + stock.getBatchCode(), LocalDateTime.now(), product));

            StockMovement movement = new StockMovement();
            movement.setProduct(product);
            movement.setWarehouse(stock.getWarehouse());
            movement.setQuantity(stock.getStock());
            movement.setType("IN");
            movement.setTimestamp(LocalDateTime.now());
            movement.setRemarks("Inbound GRN batch " + stock.getBatchCode());
            em.persist(movement);
        }
    }

    @Override
    public List<WarehouseStock> getAllStockBatches() {
        List<WarehouseStock> batches = em.createQuery(
                "SELECT s FROM WarehouseStock s JOIN FETCH s.product JOIN FETCH s.warehouse ORDER BY s.id DESC",
                WarehouseStock.class).getResultList();

        for (WarehouseStock batch : batches) {
            if (batch.getBatchCode() == null || batch.getBatchCode().trim().isEmpty()) {
                batch.setBatchCode("BAT-LEGACY-" + String.format("%08d", batch.getId()));
                em.merge(batch);
            }
        }
        return batches;
    }

    @Override
    public List<WarehouseStock> getStockBatchesForReport() {
        return em.createQuery(
                "SELECT s FROM WarehouseStock s JOIN FETCH s.product JOIN FETCH s.warehouse ORDER BY s.id DESC",
                WarehouseStock.class).getResultList();
    }
}