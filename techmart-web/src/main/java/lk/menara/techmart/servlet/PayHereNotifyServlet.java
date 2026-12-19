package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lk.menara.techmart.core.messaging.PaymentEventPublisher;
import lk.menara.techmart.payment.PayHereConfig;
import lk.menara.techmart.payment.PayHereHashUtil;
import lk.menara.techmart.payment.PaymentGatewayBean;
import lk.menara.techmart.payment.PaymentResult;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@WebServlet("/payhere-notify")
public class PayHereNotifyServlet extends HttpServlet {
    private static final Pattern ORDER_REFERENCE = Pattern.compile("^ORDER-(\\d+)$");

    @EJB
    private PaymentGatewayBean paymentGateway;

    @EJB(beanName = "PaymentEventPublisherBean")
    private PaymentEventPublisher paymentEventPublisher;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String merchantId = request.getParameter("merchant_id");
        String orderReference = request.getParameter("order_id");
        String transactionId = request.getParameter("payment_id");
        String amountText = request.getParameter("payhere_amount");
        String currency = request.getParameter("payhere_currency");
        String statusCode = request.getParameter("status_code");
        String signature = request.getParameter("md5sig");

        if (!PayHereHashUtil.verifyNotifyHash(
                merchantId, orderReference, amountText, currency, statusCode, signature)) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid payment notification.");
            return;
        }

        if (!PayHereConfig.CURRENCY.equals(currency)) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Unexpected payment currency.");
            return;
        }

        String cleanOrderRef = orderReference == null ? null : orderReference.trim();
        Matcher referenceMatcher = cleanOrderRef == null ? null : ORDER_REFERENCE.matcher(cleanOrderRef);
        if (referenceMatcher == null || !referenceMatcher.matches()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid order reference.");
            return;
        }

        if (!"2".equals(statusCode)) {
            response.setStatus(HttpServletResponse.SC_OK);
            return;
        }

        String cleanTxParam = transactionId == null ? null : transactionId.trim();
        if (cleanTxParam == null || cleanTxParam.isBlank()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing payment transaction reference.");
            return;
        }

        BigDecimal amount;
        try {
            amount = new BigDecimal(amountText);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid payment amount.");
            return;
        }
        if (amount.signum() <= 0) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid payment amount.");
            return;
        }

        PaymentResult result = paymentGateway.processNotify(
                merchantId, cleanOrderRef, amountText, currency, statusCode, signature, cleanTxParam);
        if (!result.isSuccess()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, result.getMessage());
            return;
        }

        String resolvedTxId = (result.getTransactionId() == null || result.getTransactionId().isBlank())
                ? cleanTxParam
                : result.getTransactionId().trim();

        paymentEventPublisher.publishPaymentCompleted(cleanOrderRef, resolvedTxId);
        response.setStatus(HttpServletResponse.SC_OK);
    }
}