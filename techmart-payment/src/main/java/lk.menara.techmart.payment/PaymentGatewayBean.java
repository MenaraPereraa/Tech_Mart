package lk.menara.techmart.payment;

import jakarta.ejb.EJB;
import jakarta.ejb.Stateless;

import java.math.BigDecimal;
import java.math.RoundingMode;

@Stateless
public class PaymentGatewayBean {

    @EJB
    private CircuitBreakerBean circuitBreaker;

    // @EJB
    // private OrderService orderService;

    public PaymentFormData preparePayment(String orderIds, double amount,
                                          String firstName, String lastName,
                                          String email, String phone,
                                          String address, String city) {
        if (circuitBreaker.isOpen()) {
            throw new IllegalStateException("Payment service temporarily unavailable. Please try again in a few minutes.");
        }

        if (orderIds == null || orderIds.isBlank() || !Double.isFinite(amount) || amount <= 0) {
            throw new IllegalArgumentException("A valid order reference and amount are required.");
        }

        String orderRef = "ORDER-" + orderIds;
        String formattedAmount = BigDecimal.valueOf(amount)
                .setScale(2, RoundingMode.HALF_UP)
                .toPlainString();
        String hash = PayHereHashUtil.generateHash(orderRef, new BigDecimal(formattedAmount));

        return new PaymentFormData(
                PayHereConfig.MERCHANT_ID,
                orderRef,
                "TechMart Order #" + orderIds,
                formattedAmount,
                PayHereConfig.CURRENCY,
                hash,
                firstName,
                lastName,
                email,
                phone,
                address,
                city,
                PayHereConfig.PAYHERE_URL
        );
    }

    public PaymentResult processNotify(String merchantId, String orderId, String payhereAmount,
                                       String payhereCurrency, String statusCode, String md5sig,
                                       String transactionId) {
        boolean valid = PayHereHashUtil.verifyNotifyHash(
                merchantId, orderId, payhereAmount, payhereCurrency, statusCode, md5sig);
        if (!valid) {
            return new PaymentResult(false, "Invalid payment signature", null);
        }

        if (!"2".equals(statusCode) || transactionId == null || transactionId.isBlank()) {
            return new PaymentResult(false, "Payment was not successful.", null);
        }

        circuitBreaker.recordSuccess();
        return new PaymentResult(true, "Payment successful", transactionId);
    }
}