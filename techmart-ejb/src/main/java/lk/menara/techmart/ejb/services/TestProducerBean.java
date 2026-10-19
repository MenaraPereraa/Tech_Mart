package lk.menara.techmart.ejb.services;

import jakarta.annotation.Resource;
import jakarta.ejb.Stateless;
import jakarta.jms.JMSContext;
import jakarta.jms.Topic;

@Stateless
public class TestProducerBean {

    @Resource(lookup = "jms/topic/InventoryTopic")
    private Topic inventoryTopic;

    @Resource(lookup = "java:comp/DefaultJMSConnectionFactory")
    private JMSContext jmsContext;

    public void sendTestMessage(String productId) {
        String message = "STOCK_UPDATE:" + productId;
        jmsContext.createProducer().send(inventoryTopic, message);
        System.out.println("Test message sent: " + message);
    }
}