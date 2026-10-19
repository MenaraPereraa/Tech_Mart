package lk.menara.techmart.ejb.bean;

import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.entity.Product; // මෙය import කරන්න
import lk.menara.techmart.core.entity.WarehouseStock;
import lk.menara.techmart.core.service.StockServiceInterface;
import java.util.List;

@Stateless
public class StockService implements StockServiceInterface {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @Override
    public void addStockBatch(WarehouseStock stock) {
        em.persist(stock);
        Product product = em.find(Product.class, stock.getProduct().getId());

        if (product != null) {
            int currentQty = product.getStock();
            product.setStock(currentQty + stock.getStock());

            em.merge(product);
        }
    }

    @Override
    public List<WarehouseStock> getAllStockBatches() {
        return em.createQuery("SELECT s FROM WarehouseStock s", WarehouseStock.class).getResultList();
    }
}