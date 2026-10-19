package lk.menara.techmart.ejb.services;

import jakarta.annotation.PostConstruct;
import jakarta.ejb.Singleton;
import jakarta.ejb.Startup;
import jakarta.inject.Named;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;

@Singleton
@Startup
@Named("inventoryBean")
public class InventoryBean {


    private int totalOrdersProcessed = 0;

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;


    @PostConstruct
    public void init() {

        System.out.println("InventoryBean initialized." );

    }

    public int getTotalStock(){
        Long total = em.createQuery("SELECT SUM(ws.stock) FROM WarehouseStock ws", Long.class).getSingleResult();

        return  total != null ? total.intValue() : 0;
    }


    public synchronized void incrementOrdersProcessed() {
        totalOrdersProcessed++;
    }


    public int getTotalOrdersProcessed() {
        return totalOrdersProcessed;
    }
}