package lk.menara.techmart.ejb.messaging;


import jakarta.ejb.ActivationConfigProperty;
import jakarta.ejb.EJB;
import jakarta.ejb.MessageDriven;
import jakarta.jms.JMSException;
import jakarta.jms.Message;
import jakarta.jms.MessageListener;
import jakarta.jms.TextMessage;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.ejb.services.InventoryBean;

@MessageDriven(activationConfig = {
        @ActivationConfigProperty(
                propertyName = "destinationLookup",
                propertyValue = "jms/queue/OrderQueue"
        ),

        @ActivationConfigProperty(
                propertyName = "destinationType",
                propertyValue = "jakarta.jms.Queue"
        )
})

public class OrderProcessorMDB implements MessageListener {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @EJB
    private InventoryBean inventoryBean;

    @Override
    public void onMessage(Message message) {
        try {
            if (message instanceof TextMessage) {
                String text = ((TextMessage) message).getText();
                System.out.println("MDB received: " + text);

                if (text != null && text.startsWith("ORDER:")) {
                    String orderIdStr = text.replace("ORDER:", "");
                    int orderId = Integer.parseInt(orderIdStr);

                    em.createQuery("UPDATE Order o SET o.status = 'COMPLETED' WHERE o.id = :id")
                            .setParameter("id", orderId)
                            .executeUpdate();

                    inventoryBean.incrementOrdersProcessed();
                    System.out.println("Order #" + orderId + " processed successfully");
                } else {
                    System.out.println("MDB ignored non-order message: " + text);
                }
            }
        } catch (Exception e) {
            System.err.println("Unexpected error processing order: " + e.getMessage());
        }
    }
}