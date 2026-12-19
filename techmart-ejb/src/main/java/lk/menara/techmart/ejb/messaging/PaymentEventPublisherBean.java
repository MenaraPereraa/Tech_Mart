package lk.menara.techmart.ejb.messaging;

import jakarta.annotation.Resource;
import jakarta.ejb.EJBException;
import jakarta.ejb.Stateless;
import jakarta.jms.ConnectionFactory;
import jakarta.jms.JMSContext;
import jakarta.jms.JMSException;
import jakarta.jms.MapMessage;
import jakarta.jms.Queue;
import lk.menara.techmart.core.messaging.PaymentEventPublisher;

@Stateless(name = "PaymentEventPublisherBean")
public class PaymentEventPublisherBean implements PaymentEventPublisher {
    @Resource(lookup = "jms/ConnectionFactory")
    private ConnectionFactory connectionFactory;

    @Resource(lookup = "jms/queue/PaymentCompletionQueue")
    private Queue paymentCompletionQueue;

    @Override
    public void publishPaymentCompleted(String orderRef, String transactionId) {
        if (orderRef == null || orderRef.isBlank()) {
            throw new IllegalArgumentException("A valid order reference is required.");
        }
        if (transactionId == null || transactionId.isBlank()) {
            throw new IllegalArgumentException("A transaction ID is required.");
        }

        try (JMSContext context = connectionFactory.createContext()) {
            MapMessage message = context.createMapMessage();
            message.setString("orderRef", orderRef.trim());
            message.setString("transactionId", transactionId.trim());
            context.createProducer().send(paymentCompletionQueue, message);
        } catch (JMSException e) {
            throw new EJBException("Could not publish payment completion event.", e);
        }
    }
}
