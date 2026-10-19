package lk.menara.techmart.payment;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;

public class PayHereHashUtil {

    public static String generateHash(String orderId, double amount) {
        try {
            String hashedSecret = md5(PayHereConfig.MERCHANT_SECRET).toUpperCase();

            String amountFormatted = new BigDecimal(amount)
                    .setScale(2, RoundingMode.HALF_UP)
                    .toPlainString();

            String raw = PayHereConfig.MERCHANT_ID
                    + orderId
                    + amountFormatted
                    + PayHereConfig.CURRENCY
                    + hashedSecret;

            return md5(raw).toUpperCase();

        } catch (Exception e) {
            throw new RuntimeException("Hash generation failed", e);
        }
    }

    public static boolean verifyNotifyHash(String merchantOrderId, String payhereAmount,
                                           String payhereCurrency, String statusCode,
                                           String md5sig, String sig) {
        try {
            String hashedSecret = md5(PayHereConfig.MERCHANT_SECRET).toUpperCase();
            String raw = PayHereConfig.MERCHANT_ID
                    + merchantOrderId
                    + payhereAmount
                    + payhereCurrency
                    + statusCode
                    + hashedSecret;
            return md5(raw).toUpperCase().equals(md5sig.toUpperCase());
        } catch (Exception e) {
            return false;
        }
    }

    private static String md5(String input) throws Exception {
        MessageDigest md = MessageDigest.getInstance("MD5");
        byte[] hash = md.digest(input.getBytes(StandardCharsets.UTF_8));
        StringBuilder sb = new StringBuilder();
        for (byte b : hash) {
            sb.append(String.format("%02x", b));
        }
        return sb.toString();
    }
}