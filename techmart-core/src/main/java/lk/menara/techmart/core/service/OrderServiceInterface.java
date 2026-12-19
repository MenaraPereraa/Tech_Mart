package lk.menara.techmart.core.service;

import lk.menara.techmart.core.dto.InvoiceSummaryDTO;
import lk.menara.techmart.core.dto.OrderDTO;
import lk.menara.techmart.core.entity.Order;
import lk.menara.techmart.core.entity.User;
import java.util.List;
import java.util.concurrent.Future;

public interface OrderServiceInterface {

    int createPendingOrder(int productId, int quantity, String name, String phone, String email, String address, User user);

    void confirmOrder(int orderId);

    List<OrderDTO> getAllOrders();

    OrderDTO getOrderById(Integer id);

    Future<String> sendStockAlertEmail(String email, String messageBody);
    void completeOrder(int orderId);
    void updateOrderStatus(int orderId, String status);

    Order findOrderById(int orderId);

    String getOrderStatusForUser(int orderId, Long userId);

    String getPaymentStatusForUser(int orderId, Long userId);

    InvoiceSummaryDTO getInvoiceSummaryForUser(int orderId, Long userId);
}