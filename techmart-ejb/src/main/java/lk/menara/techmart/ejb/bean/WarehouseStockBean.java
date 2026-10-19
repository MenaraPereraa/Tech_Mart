package lk.menara.techmart.ejb.bean;

import jakarta.ejb.Stateless;
import jakarta.inject.Named;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.entity.WarehouseStock;
import java.util.List;

@Stateless
@Named("warehouseStockBean")
public class WarehouseStockBean {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    public List<WarehouseStock> getAllWarehouseStock() {
        return em.createQuery(
                        "SELECT ws FROM WarehouseStock ws JOIN FETCH ws.warehouse JOIN FETCH ws.product ORDER BY ws.warehouse.name, ws.product.title",
                        WarehouseStock.class)
                .getResultList();
    }
}