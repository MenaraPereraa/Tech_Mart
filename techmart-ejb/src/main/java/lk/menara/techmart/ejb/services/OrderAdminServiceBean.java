package lk.menara.techmart.ejb.services;

import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.dto.OrderDTO;
import lk.menara.techmart.core.entity.Order;
import lk.menara.techmart.core.service.OrderAdminServiceInterface;

import java.util.ArrayList;
import java.util.List;

@Stateless(name = "AdminOrderServiceBean")
public class OrderAdminServiceBean implements OrderAdminServiceInterface {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @Override
    public List<OrderDTO> getAllOrders() {
        List<Order> orders = em.createQuery(
                "SELECT o FROM Order o JOIN FETCH o.product JOIN FETCH o.user ORDER BY o.id DESC",
                Order.class).getResultList();

        List<OrderDTO> dtoList = new ArrayList<>();
        for (Order o : orders) {
            OrderDTO dto = new OrderDTO();
            dto.setId(o.getId());
            dto.setQuantity(o.getQuantity());
            dto.setStatus(o.getStatus());
            dto.setCreatedAt(o.getCreatedAt());
            dto.setProductName(o.getProduct() != null ? o.getProduct().getTitle() : "N/A");
            dto.setUsername(o.getUser() != null ? o.getUser().getUsername() : "Unknown");
            dto.setCustomerName(o.getCustomerName());
            dto.setCustomerEmail(o.getCustomerEmail());
            dto.setDeliveryAddress(o.getDeliveryAddress());
            dtoList.add(dto);
        }
        return dtoList;
    }

    @Override
    public OrderDTO getOrderById(Integer id) {
        Order o = em.find(Order.class, id);
        if (o == null) return null;

        OrderDTO dto = new OrderDTO();
        dto.setId(o.getId());
        dto.setQuantity(o.getQuantity());
        dto.setStatus(o.getStatus());
        dto.setCreatedAt(o.getCreatedAt());
        dto.setProductName(o.getProduct().getTitle());
        dto.setUsername(o.getUser().getUsername());
        dto.setCustomerName(o.getCustomerName());
        dto.setCustomerEmail(o.getCustomerEmail());
        dto.setDeliveryAddress(o.getDeliveryAddress());
        return dto;
    }
}