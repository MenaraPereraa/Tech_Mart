package lk.menara.techmart.ejb.bean;

import jakarta.ejb.Stateless;
import jakarta.ejb.TransactionAttribute;
import jakarta.ejb.TransactionAttributeType;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.entity.CartItem;
import lk.menara.techmart.core.entity.Product;
import lk.menara.techmart.core.entity.Role;
import lk.menara.techmart.core.entity.User;
import org.mindrot.jbcrypt.BCrypt;
import java.util.List;

@Stateless
public class UserServiceBean {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public User register(String username, String email, String plainPassword) {
        Role buyerRole = findRoleByName("BUYER");
        if (buyerRole == null) {
            buyerRole = new Role("BUYER");
            em.persist(buyerRole);
            em.flush();
        }

        User user = new User();
        user.setUsername(username);
        user.setEmail(email);
        user.setPassword(BCrypt.hashpw(plainPassword, BCrypt.gensalt()));
        user.setRole(buyerRole);
        em.persist(user);
        return user;
    }

    public User login(String email, String plainPassword) {
        List<User> users = em.createQuery("SELECT u FROM User u WHERE u.email = :email", User.class)
                .setParameter("email", email)
                .getResultList();

        if (users.isEmpty()) {
            return null;
        }

        User user = users.get(0);
        return BCrypt.checkpw(plainPassword, user.getPassword()) ? user : null;
    }

    public List<CartItem> getDbCartItems(Long userId) {
        return em.createQuery("SELECT c FROM CartItem c WHERE c.user.id = :userId", CartItem.class)
                .setParameter("userId", userId)
                .getResultList();
    }

    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public void saveOrUpdateCartItem(Long userId, int productId, int qty) {
        List<CartItem> existing = em.createQuery(
                        "SELECT c FROM CartItem c WHERE c.user.id = :userId AND c.product.id = :productId", CartItem.class)
                .setParameter("userId", userId)
                .setParameter("productId", productId)
                .getResultList();

        if (!existing.isEmpty()) {
            CartItem item = existing.get(0);
            item.setQuantity(qty);
            em.merge(item);
        } else {
            User user = em.find(User.class, userId);
            Product product = em.find(Product.class, productId);
            if (user != null && product != null) {
                em.persist(new CartItem(user, product, qty));
            }
        }
        em.flush();
        em.clear();
    }

    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public void removeDbCartItem(Long userId, int productId) {
        em.createQuery("DELETE FROM CartItem c WHERE c.user.id = :userId AND c.product.id = :productId")
                .setParameter("userId", userId)
                .setParameter("productId", productId)
                .executeUpdate();
        em.flush();
        em.clear();
    }

    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public void clearDbCart(Long userId) {
        em.createQuery("DELETE FROM CartItem c WHERE c.user.id = :userId")
                .setParameter("userId", userId)
                .executeUpdate();
        em.flush();
        em.clear();
    }

    private Role findRoleByName(String roleName) {
        List<Role> roles = em.createQuery(
                        "SELECT r FROM Role r WHERE r.roleName = :name", Role.class)
                .setParameter("name", roleName)
                .getResultList();
        return roles.isEmpty() ? null : roles.get(0);
    }
}