package lk.menara.techmart.ejb.messaging;

import jakarta.ejb.ActivationConfigProperty;
import jakarta.ejb.MessageDriven;
import jakarta.jms.Message;
import jakarta.jms.MessageListener;
import jakarta.jms.TextMessage;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;

@MessageDriven(activationConfig = {
        @ActivationConfigProperty(propertyName = "destinationLookup", propertyValue = "jms/topic/InventoryTopic"),
        @ActivationConfigProperty(propertyName = "destinationType", propertyValue = "jakarta.jms.Topic"),
        @ActivationConfigProperty(propertyName = "subscriptionDurability", propertyValue = "NonDurable")
})
public class InventoryTopicSubscriberMDB implements MessageListener {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @Override
    public void onMessage(Message message) {
        try {
            if (message instanceof TextMessage) {
                String text = ((TextMessage) message).getText();
                System.out.println("[InventoryMDB] Received message: " + text);

                if (text.startsWith("ORDER_CONFIRMED:")) {
                    String productId = text.split(":")[1];
                    System.out.println("[InventoryMDB] Order confirmed for product: " + productId);
                }
            }
        } catch (Exception e) {
            System.err.println("[InventoryMDB] Error processing message: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
