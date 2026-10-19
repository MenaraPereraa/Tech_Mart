package lk.menara.techmart.payment;

import jakarta.ejb.EJB;
import jakarta.ejb.Stateless;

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
        boolean simulateError = true;
        if (simulateError) {
            throw new IllegalStateException("Simulated Payment Gateway Failure!");
        }

        if (circuitBreaker.isOpen()) {
            throw new IllegalStateException("Payment service temporarily unavailable. Please try again in a few minutes.");
        }

        String orderRef = "ORDER-" + orderIds;
        String hash = PayHereHashUtil.generateHash(orderRef, amount);

        return new PaymentFormData(
                PayHereConfig.MERCHANT_ID,
                orderRef,
                "TechMart Order #" + orderIds,
                amount,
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

    public PaymentResult processNotify(String merchantOrderId, String payhereAmount,
                                       String payhereCurrency, String statusCode,
                                       String md5sig) {
        try {
            boolean valid = PayHereHashUtil.verifyNotifyHash(
                    merchantOrderId, payhereAmount, payhereCurrency, statusCode, md5sig, md5sig);

            if (!valid) {
                circuitBreaker.recordFailure();
                return new PaymentResult(false, "Invalid payment signature", null);
            }

            if ("2".equals(statusCode)) {
                circuitBreaker.recordSuccess();
                return new PaymentResult(true, "Payment successful", merchantOrderId);
            } else {
                circuitBreaker.recordFailure();
                return new PaymentResult(false, "Payment failed with status: " + statusCode, null);
            }
        } catch (Exception e) {
            System.err.println("DEBUG: Payment processing error: " + e.getMessage());
            circuitBreaker.recordFailure();
            return new PaymentResult(false, "Internal processing error", null);
        }
    }
}