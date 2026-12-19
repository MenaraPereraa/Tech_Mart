package lk.menara.techmart.ejb.messaging;


import jakarta.ejb.ActivationConfigProperty;
import jakarta.ejb.EJB;
import jakarta.ejb.MessageDriven;
import jakarta.jms.Message;
import jakarta.jms.MessageListener;
import jakarta.jms.TextMessage;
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

                    inventoryBean.incrementOrdersProcessed();
                    System.out.println("Order message processed for #" + orderId
                            + "; verified payment controls order completion");
                } else {
                    System.out.println("MDB ignored non-order message: " + text);
                }
            }
        } catch (Exception e) {
            System.err.println("Unexpected error processing order: " + e.getMessage());
        }
    }
}