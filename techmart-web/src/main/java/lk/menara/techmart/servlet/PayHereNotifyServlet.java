package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lk.menara.techmart.core.entity.Order;
import lk.menara.techmart.core.entity.Payment;
import lk.menara.techmart.core.service.OrderServiceInterface;
import lk.menara.techmart.core.service.PaymentServiceInterface;
import lk.menara.techmart.payment.PayHereHashUtil;

import java.io.IOException;
import java.time.LocalDateTime;

@WebServlet("/payhere-notify")
public class PayHereNotifyServlet extends HttpServlet {

    @EJB
    private PaymentServiceInterface paymentService;

    @EJB
    private OrderServiceInterface orderService;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String merchantOrderId = request.getParameter("merchant_order_id");
        String transactionId = request.getParameter("payment_id");
        String amount = request.getParameter("payhere_amount");
        String status = request.getParameter("status");
        String merchantId = request.getParameter("merchant_id");
        String orderId = request.getParameter("order_id");
        String md5sig = request.getParameter("md5sig");

        System.out.println("PayHere Notification Received - Order: " + merchantOrderId + " Status: " + status);

        boolean isHashValid = PayHereHashUtil.verifyNotifyHash(merchantId, orderId, amount, "LKR", status, md5sig);

        if (isHashValid) {
            if ("2".equals(status)) {
                try {
                    Order order = orderService.findOrderById(Integer.parseInt(merchantOrderId));

                    if (order != null) {
                        Payment payment = new Payment();
                        payment.setTransactionId(transactionId);
                        payment.setAmount(Double.parseDouble(amount));
                        payment.setStatus("Success");
                        payment.setPaymentDate(LocalDateTime.now());
                        payment.setOrder(order);
                        payment.setPaymentMethod("PayHere");

                        paymentService.savePayment(payment);
                        orderService.updateOrderStatus(order.getId(), "Paid");

                        System.out.println("Payment saved and Order #" + order.getId() + " updated to Paid.");
                    } else {
                        System.err.println("Order not found for ID: " + merchantOrderId);
                    }
                } catch (Exception e) {
                    System.err.println("Error saving payment: " + e.getMessage());
                    e.printStackTrace();
                }
            } else {
                System.err.println("Payment failed or pending. Status: " + status);
            }
        } else {
            System.err.println("Invalid Hash Signature received!");
        }
    }
}