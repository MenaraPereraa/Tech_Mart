package lk.menara.techmart.ejb.bean;

import jakarta.ejb.EJB;
import jakarta.ejb.Schedule;
import jakarta.ejb.Singleton;
import jakarta.ejb.TransactionAttribute;
import jakarta.ejb.TransactionAttributeType;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.entity.WarehouseStock;
import lk.menara.techmart.core.service.OrderServiceInterface;
import lk.menara.techmart.ejb.messaging.OrderQueueProducer;
import java.util.List;

@Singleton
public class WarehouseSyncBean {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @EJB
    private OrderQueueProducer producer;

    @EJB
    private OrderServiceInterface orderService;

    @Schedule(hour = "*", minute = "0", second = "0", persistent = false)
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public void syncInventory(){
        List<WarehouseStock> lowStockList = em.createQuery(
                        "SELECT ws FROM WarehouseStock ws WHERE ws.stock <= 3", WarehouseStock.class)
                .getResultList();

        for(WarehouseStock ws : lowStockList){
            List<String> registeredEmails = em.createQuery(
                            "SELECT sa.email FROM StockAlert sa WHERE sa.product.id = :pid", String.class)
                    .setParameter("pid", ws.getProduct().getId())
                    .getResultList();

            String emailBody = "Stock Alert: Product " + ws.getProduct().getId() +
                    " in Warehouse " + ws.getWarehouse().getId() +
                    " is low. Current stock: " + ws.getStock();

            for (String email : registeredEmails) {
                orderService.sendStockAlertEmail(email, emailBody);
            }
            orderService.sendStockAlertEmail("menaraperera1123@gmail.com", emailBody);

            List<WarehouseStock> donors = em.createQuery(
                            "SELECT ws FROM WarehouseStock ws WHERE ws.product.id = :pid AND ws.warehouse.id != :wid AND ws.stock > 5 ORDER BY ws.stock DESC",
                            WarehouseStock.class)
                    .setParameter("pid", ws.getProduct().getId())
                    .setParameter("wid", ws.getWarehouse().getId())
                    .setMaxResults(1)
                    .getResultList();

            if(!donors.isEmpty()){
                WarehouseStock donor = donors.get(0);
                int transfer = donor.getStock() / 2;
                donor.setStock(donor.getStock() - transfer);
                ws.setStock(ws.getStock() + transfer);
                em.merge(donor);
                em.merge(ws);
                em.flush();
                producer.broadcastInventoryUpdate("STOCK_UPDATE:" + ws.getProduct().getId());
            }
        }
    }
}