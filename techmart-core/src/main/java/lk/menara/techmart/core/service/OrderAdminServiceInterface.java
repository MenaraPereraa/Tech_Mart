package lk.menara.techmart.core.service;

import lk.menara.techmart.core.dto.OrderDTO;
import java.util.List;

public interface OrderAdminServiceInterface {
    List<OrderDTO> getAllOrders();
    OrderDTO getOrderById(Integer id);

    // void updateOrderStatus(int orderId, String newStatus);
    // List<OrderDTO> getOrdersByStatus(String status);
}