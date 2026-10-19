package lk.menara.techmart.ejb.services;

import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.entity.Product;
import lk.menara.techmart.core.entity.StockAlert;


import java.time.LocalDateTime;

@Stateless
public class StockAlertBean {
    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    public void registerAlert(Long productId, String email) {
        Product product = em.find(Product.class, productId.intValue());
        if (product != null) {
            StockAlert alert = new StockAlert();
            alert.setProduct(product);
            alert.setEmail(email);
            alert.setAlertDate(LocalDateTime.now());
            em.persist(alert);
        }
    }
}