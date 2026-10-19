package lk.menara.techmart.core.service;

import lk.menara.techmart.core.dto.OrderDTO;

import java.time.LocalDate;
import java.util.List;

public interface IOrderService {
    List<OrderDTO> getAllOrders();
    List<OrderDTO> getOrdersByDate(LocalDate date);
    OrderDTO getOrderById(int id);
    int placeOrder(int productId, int userId, int quantity);
    void markOrderCompleted(int orderId);

    void completeOrder(int orderId);

    void sendOrderConfirmationEmail(List<Integer> orderIds);
}