package lk.menara.techmart.core.service;

import java.math.BigDecimal;
import java.util.List;
import lk.menara.techmart.core.entity.Payment;

public interface PaymentServiceInterface {
    void createPendingPayments(List<Payment> payments);

    List<Integer> completeVerifiedPayment(String orderReference, String transactionId, BigDecimal amount);

    void markPaymentCompleted(String orderRef, String transactionId);
}