package lk.menara.techmart.ejb.messaging;

import jakarta.annotation.Resource;
import jakarta.ejb.Stateless;
import jakarta.inject.Inject;
import jakarta.jms.JMSContext;
import jakarta.jms.Queue;
import jakarta.jms.Topic;

@Stateless
public class OrderQueueProducer {

    @Inject
    private JMSContext context;

    @Resource(lookup = "jms/queue/OrderQueue")
    private Queue orderQueue;

    @Resource(lookup = "jms/topic/InventoryTopic")
    private Topic inventoryTopic;

    @Resource(lookup = "jms/topic/StockTopic")
    private Topic stockTopic;

    public void sendOrderMessage(String message) {
        context.createProducer().send(orderQueue, message);
    }

    public void broadcastInventoryUpdate(String update) {
        context.createProducer().send(inventoryTopic, update);
    }

    public void broadcastStockAlert(int productId, String productName) {
        String message = "RESTOCK:productId=" + productId + ":productName=" + productName;
        context.createProducer().send(stockTopic, message);
    }

    public void sendMonitoringEvent(String eventData) {
        context.createProducer().send(orderQueue, eventData);
    }
}