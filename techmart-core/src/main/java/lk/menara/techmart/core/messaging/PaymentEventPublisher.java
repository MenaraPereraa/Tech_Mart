package lk.menara.techmart.core.messaging;

import jakarta.ejb.Local;

@Local
public interface PaymentEventPublisher {
    void publishPaymentCompleted(String orderRef, String transactionId);
}
