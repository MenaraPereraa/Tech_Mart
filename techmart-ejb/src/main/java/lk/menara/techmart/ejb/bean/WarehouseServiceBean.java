package lk.menara.techmart.ejb.bean;

import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.dto.StockMovementCountsDTO;
import lk.menara.techmart.core.entity.Warehouse;
import lk.menara.techmart.core.entity.Product;
import lk.menara.techmart.core.entity.StockMovement;
import lk.menara.techmart.core.service.WarehouseServiceInterface;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Locale;

@Stateless
public class WarehouseServiceBean implements WarehouseServiceInterface {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @Override
    public void addWarehouse(Warehouse warehouse) {
        em.persist(warehouse);
    }

    @Override
    public void updateWarehouse(Warehouse warehouse) {
        em.merge(warehouse);
    }

    @Override
    public void toggleWarehouseStatus(Integer id, boolean status) {
        Warehouse warehouse = em.find(Warehouse.class, id);
        if (warehouse != null) {
            warehouse.setActive(status);
            em.merge(warehouse);
        }
    }

    @Override
    public Warehouse getWarehouseById(Integer id) {
        return em.find(Warehouse.class, id);
    }

    @Override
    public List<Warehouse> getAllWarehouses() {
        return em.createQuery("SELECT w FROM Warehouse w ORDER BY w.id DESC", Warehouse.class).getResultList();
    }

    @Override
    public void recordMovement(Product p, Warehouse w, int qty, String type, String remark) {
        StockMovement sm = new StockMovement();
        sm.setProduct(p);
        sm.setWarehouse(w);
        sm.setQuantity(qty);
        sm.setType(type);
        sm.setTimestamp(LocalDateTime.now());
        sm.setRemarks(remark);
        em.persist(sm);
    }

    @Override
    public List<StockMovement> getAllStockMovements() {
        return em.createQuery("SELECT s FROM StockMovement s ORDER BY s.timestamp DESC", StockMovement.class)
                .getResultList();
    }

    @Override
    public List<StockMovement> getRecentStockMovements(int maxResults) {
        return em.createQuery(
                        "SELECT s FROM StockMovement s LEFT JOIN FETCH s.product " +
                                "JOIN FETCH s.warehouse ORDER BY s.timestamp DESC",
                        StockMovement.class)
                .setMaxResults(Math.max(1, maxResults))
                .getResultList();
    }

    @Override
    public StockMovementCountsDTO getStockMovementCounts() {
        StockMovementCountsDTO counts = new StockMovementCountsDTO();
        List<Object[]> rows = em.createQuery(
                        "SELECT s.type, COUNT(s) FROM StockMovement s GROUP BY s.type",
                        Object[].class)
                .getResultList();

        for (Object[] row : rows) {
            if (row[0] == null) continue;
            String type = row[0].toString().trim().toUpperCase(Locale.ROOT);
            long count = ((Number) row[1]).longValue();
            switch (type) {
                case "IN" -> counts.setInCount(counts.getInCount() + count);
                case "OUT" -> counts.setOutCount(counts.getOutCount() + count);
                case "LOG" -> counts.setLogCount(counts.getLogCount() + count);
            }
        }
        return counts;
    }
}