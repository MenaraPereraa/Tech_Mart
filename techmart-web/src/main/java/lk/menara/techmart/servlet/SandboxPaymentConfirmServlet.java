package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lk.menara.techmart.core.messaging.PaymentEventPublisher;
import lk.menara.techmart.payment.PayHereConfig;

import java.io.IOException;
import java.net.URI;
import java.net.URISyntaxException;
import java.util.Set;
import java.util.regex.Pattern;

@WebServlet("/api/payment/sandbox-confirm")
public class SandboxPaymentConfirmServlet extends HttpServlet {
    private static final String ENABLE_PROPERTY = "techmart.payment.sandbox-confirm.enabled";
    private static final String ENVIRONMENT_PROPERTY = "techmart.environment";
    private static final Pattern ORDER_REFERENCE = Pattern.compile("^ORDER-\\d+$");
    private static final Set<String> LOOPBACK_ADDRESSES = Set.of(
            "127.0.0.1", "::1", "0:0:0:0:0:0:0:1");

    @EJB(beanName = "PaymentEventPublisherBean")
    private PaymentEventPublisher paymentEventPublisher;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (!isEnabled() || !isLoopback(request.getRemoteAddr())
                || !isLocalHost(request.getServerName()) || !hasLocalOrigin(request)) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String orderRef = request.getParameter("orderRef");
        String transactionId = request.getParameter("transactionId");
        if (orderRef == null || !ORDER_REFERENCE.matcher(orderRef.trim()).matches()
                || transactionId == null || transactionId.isBlank() || transactionId.trim().length() > 100) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    "A valid order reference and transaction ID are required.");
            return;
        }

        paymentEventPublisher.publishPaymentCompleted(orderRef.trim(), transactionId.trim());
        response.setStatus(HttpServletResponse.SC_ACCEPTED);
        response.setContentType("application/json;charset=UTF-8");
        response.getWriter().write("{\"accepted\":true}");
    }

    private boolean isEnabled() {
        return PayHereConfig.isSandbox()
                && "sandbox".equalsIgnoreCase(System.getProperty(ENVIRONMENT_PROPERTY, ""))
                && Boolean.parseBoolean(System.getProperty(ENABLE_PROPERTY, "false"));
    }

    private boolean isLoopback(String address) {
        String normalized = normalizeHost(address);
        return normalized != null && LOOPBACK_ADDRESSES.contains(normalized);
    }

    private boolean isLocalHost(String host) {
        return "localhost".equals(normalizeHost(host)) || isLoopback(host);
    }

    private boolean hasLocalOrigin(HttpServletRequest request) {
        String origin = request.getHeader("Origin");
        if (origin == null || origin.isBlank()) {
            return true;
        }
        try {
            return isLocalHost(new URI(origin).getHost());
        } catch (URISyntaxException e) {
            return false;
        }
    }

    private String normalizeHost(String host) {
        if (host == null) {
            return null;
        }
        String normalized = host.toLowerCase(java.util.Locale.ROOT);
        if (normalized.startsWith("[") && normalized.endsWith("]")) {
            return normalized.substring(1, normalized.length() - 1);
        }
        return normalized;
    }
}