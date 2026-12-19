package lk.menara.techmart.ejb.messaging;

import jakarta.ejb.ActivationConfigProperty;
import jakarta.ejb.EJB;
import jakarta.ejb.EJBException;
import jakarta.ejb.MessageDriven;
import jakarta.annotation.Resource;
import jakarta.jms.JMSException;
import jakarta.jms.MapMessage;
import jakarta.jms.Message;
import jakarta.jms.MessageListener;
import jakarta.jms.Queue;
import lk.menara.techmart.core.service.PaymentServiceInterface;

import java.util.logging.Level;
import java.util.logging.Logger;

@MessageDriven(activationConfig = {
        @ActivationConfigProperty(propertyName = "destinationLookup", propertyValue = "jms/queue/PaymentCompletionQueue"),
        @ActivationConfigProperty(propertyName = "destinationType", propertyValue = "jakarta.jms.Queue")
})
public class PaymentCompletionMDB implements MessageListener {
    private static final Logger LOGGER = Logger.getLogger(PaymentCompletionMDB.class.getName());

    @Resource(lookup = "jms/queue/PaymentCompletionQueue")
    private Queue paymentCompletionQueue;

    @EJB
    private PaymentServiceInterface paymentService;

    @Override
    public void onMessage(Message message) {
        if (!(message instanceof MapMessage)) {
            EJBException error = new EJBException("Payment completion message must be a MapMessage.");
            LOGGER.log(Level.SEVERE, error.getMessage(), error);
            throw error;
        }

        try {
            MapMessage mapMessage = (MapMessage) message;
            String orderRef = mapMessage.getString("orderRef");
            String transactionId = mapMessage.getString("transactionId");
            paymentService.markPaymentCompleted(orderRef, transactionId);
        } catch (JMSException | RuntimeException e) {
            LOGGER.log(Level.SEVERE, "Payment completion event failed; message will be rolled back for retry.", e);
            throw new EJBException("Could not process payment completion message.", e);
        }
    }
}
