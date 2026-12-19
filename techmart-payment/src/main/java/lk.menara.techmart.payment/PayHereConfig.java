package lk.menara.techmart.payment;

public class PayHereConfig {

    public static final String MERCHANT_ID = "1231571";
    public static final String MERCHANT_SECRET = "NDIyNzAzODE0MjQ4NzE3MzkxMjQ2NDg2MjU2NTI5NjMzNTUzMzM=";
    public static final String CURRENCY ="LKR";
    public static final String PAYHERE_URL = "https://sandbox.payhere.lk/pay/checkout";

    public static boolean isSandbox() {
        return PAYHERE_URL.startsWith("https://sandbox.payhere.lk/");
    }
}
