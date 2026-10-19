package lk.menara.techmart.core.audit;

import jakarta.persistence.PostPersist;
import lk.menara.techmart.core.entity.Order;

public class AuditListener {

    @PostPersist
    public void onPostPersist(Object entity) {
        if (entity instanceof Order) {
            Order order = (Order) entity;
            System.out.println("Audit: New Order created with ID: " + order.getId());
        }
    }
}