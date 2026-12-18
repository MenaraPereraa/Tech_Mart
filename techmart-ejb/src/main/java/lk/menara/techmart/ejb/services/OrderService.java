package lk.menara.techmart.ejb.services;

import jakarta.ejb.EJB;
import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.dto.OrderDTO;
import lk.menara.techmart.core.entity.Order;
import lk.menara.techmart.core.entity.Product;
import lk.menara.techmart.core.entity.WarehouseStock;
import lk.menara.techmart.core.entity.User;
import lk.menara.techmart.core.service.OrderServiceInterface;
import lk.menara.techmart.core.websocket.StockWebSocket;
import lk.menara.techmart.ejb.messaging.OrderQueueProducer;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.concurrent.Future;

@Stateless
public class OrderService implements OrderServiceInterface {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @EJB
    private OrderQueueProducer producer;

    @Override
    public Order findOrderById(int orderId) {
        return em.find(Order.class, orderId);
    }

    @Override
    public int createPendingOrder(int productId, int quantity, String name,
                                  String phone, String email, String address, User user) {

        Product product = em.find(Product.class, productId);
        if (product == null) throw new IllegalArgumentException("Product not found: " + productId);

        synchronized (this) {
            if (product.getStock() < quantity) {
                throw new IllegalStateException("Not enough stock!");
            }

            product.setStock(product.getStock() - quantity);
            em.merge(product);

            List<WarehouseStock> stocks = em.createQuery(
                            "SELECT ws FROM WarehouseStock ws WHERE ws.product.id = :pid ORDER BY ws.id",
                            WarehouseStock.class)
                    .setParameter("pid", productId)
                    .getResultList();

            int toDeduct = quantity;
            for (WarehouseStock ws : stocks) {
                if (toDeduct <= 0) break;
                int available = ws.getStock() == null ? 0 : ws.getStock();
                int deduct = Math.min(available, toDeduct);
                ws.setStock(available - deduct);
                em.merge(ws);
                toDeduct -= deduct;
            }
        }

        Order order = new Order();
        order.setProduct(product);
        order.setQuantity(quantity);
        order.setCustomerName(name);
        order.setCustomerPhone(phone);
        order.setCustomerEmail(email);
        order.setDeliveryAddress(address);
        order.setUser(user);
        order.setStatus("PENDING");
        order.setCreatedAt(LocalDateTime.now());
        em.persist(order);
        em.flush();

        return order.getId();
    }

    @Override
    public void updateOrderStatus(int orderId, String status) {
        Order order = em.find(Order.class, orderId);
        if (order != null) {
            order.setStatus(status);
            em.merge(order);
        }
    }

    @Override
    public void confirmOrder(int orderId) {
        Order order = em.find(Order.class, orderId);
        if (order != null) {
            order.setStatus("COMPLETED");
            em.merge(order);
        }
    }

    @Override
    public void completeOrder(int orderId) { updateOrderStatus(orderId, "COMPLETED"); }

    @Override
    public List<OrderDTO> getAllOrders() {
        List<Order> orders = em.createQuery(
                        "SELECT o FROM Order o LEFT JOIN FETCH o.product LEFT JOIN FETCH o.user ORDER BY o.id DESC",
                        Order.class)
                .getResultList();

        List<OrderDTO> result = new ArrayList<>();
        for (Order order : orders) {
            OrderDTO dto = new OrderDTO();
            dto.setId(order.getId());
            dto.setQuantity(order.getQuantity());
            dto.setStatus(normalizeStatus(order.getStatus()));
            dto.setCreatedAt(order.getCreatedAt());
            dto.setProductName(order.getProduct() != null ? order.getProduct().getTitle() : "Unknown product");
            dto.setUsername(order.getUser() != null ? order.getUser().getUsername() : "Unknown");
            dto.setCustomerName(order.getCustomerName());
            dto.setCustomerPhone(order.getCustomerPhone());
            dto.setCustomerEmail(order.getCustomerEmail());
            dto.setDeliveryAddress(order.getDeliveryAddress());
            result.add(dto);
        }
        return result;
    }

    @Override
    public OrderDTO getOrderById(Integer id) {
        Order order = em.find(Order.class, id);
        if (order == null) return null;
        return getAllOrders().stream()
                .filter(dto -> dto.getId().equals(id))
                .findFirst()
                .orElse(null);
    }

    private String normalizeStatus(String status) {
        if (status == null || status.trim().isEmpty()) return "PENDING";
        return status.trim().toUpperCase(Locale.ROOT).replace(' ', '_');
    }

    @Override
    public Future<String> sendStockAlertEmail(String email, String messageBody) { return null; }
}