package lk.menara.techmart.payment;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.Locale;

public class PayHereHashUtil {

    public static String generateHash(String orderId, BigDecimal amount) {
        if (orderId == null || orderId.isBlank()) {
            throw new IllegalArgumentException("Order reference is required.");
        }
        if (amount == null || amount.signum() <= 0) {
            throw new IllegalArgumentException("A positive payment amount is required.");
        }
        String hashedSecret = md5(PayHereConfig.MERCHANT_SECRET).toUpperCase(Locale.ROOT);

        String amountFormatted = amount.setScale(2, RoundingMode.HALF_UP).toPlainString();

        String raw = PayHereConfig.MERCHANT_ID
                + orderId
                + amountFormatted
                + PayHereConfig.CURRENCY
                + hashedSecret;

        return md5(raw).toUpperCase(Locale.ROOT);
    }

    public static boolean verifyNotifyHash(String merchantId, String orderId, String payhereAmount,
                                           String payhereCurrency, String statusCode, String md5sig) {
        if (merchantId == null || !PayHereConfig.MERCHANT_ID.equals(merchantId.trim())
                || orderId == null || orderId.isBlank()
                || payhereAmount == null || payhereAmount.isBlank()
                || payhereCurrency == null || payhereCurrency.isBlank()
                || statusCode == null || statusCode.isBlank()
                || md5sig == null || md5sig.trim().length() != 32) {
            return false;
        }
        String hashedSecret = md5(PayHereConfig.MERCHANT_SECRET).toUpperCase(Locale.ROOT);
        String raw = merchantId.trim() + orderId + payhereAmount + payhereCurrency + statusCode + hashedSecret;
        byte[] expected = md5(raw).toUpperCase(Locale.ROOT).getBytes(StandardCharsets.US_ASCII);
        byte[] received = md5sig.trim().toUpperCase(Locale.ROOT).getBytes(StandardCharsets.US_ASCII);
        return MessageDigest.isEqual(expected, received);
    }

    private static String md5(String input) {
        try {
            MessageDigest md = MessageDigest.getInstance("MD5");
            byte[] hash = md.digest(input.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : hash) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("MD5 is unavailable.", e);
        }
    }
}