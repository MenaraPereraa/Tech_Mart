package lk.menara.techmart.ejb.bean;

import jakarta.ejb.Stateful;
import jakarta.enterprise.context.SessionScoped;
import jakarta.inject.Named;
import lk.menara.techmart.core.entity.CartItem;
import lk.menara.techmart.core.entity.Product;
import java.io.Serializable;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Named("cartBean")
@SessionScoped
public class CartBean implements Serializable {

    private static final long serialVersionUID = 1L;
    private Map<Product, Integer> cartItems = new LinkedHashMap<>();

    public void addItem(Product product) {
        for (Map.Entry<Product, Integer> entry : cartItems.entrySet()) {
            if (entry.getKey().getId() == product.getId()) {
                entry.setValue(entry.getValue() + 1);
                return;
            }
        }
        cartItems.put(product, 1);
    }

    public void updateQuantity(int productId, int qty) {
        for (Map.Entry<Product, Integer> entry : cartItems.entrySet()) {
            if (entry.getKey().getId() == productId) {
                if (qty >= 1) {
                    entry.setValue(qty);
                }
                break;
            }
        }
    }

    public void removeItem(int productId) {
        cartItems.entrySet().removeIf(e -> e.getKey().getId() == productId);
    }

    public void checkout() {
        cartItems.clear();
    }

    public Map<Product, Integer> getCartItems() {
        return cartItems;
    }

    public int getTotalItems() {
        return cartItems.values().stream().mapToInt(Integer::intValue).sum();
    }

    public double getTotalPrice() {
        double total = 0.0;
        for (Map.Entry<Product, Integer> entry : cartItems.entrySet()) {
            if (entry.getKey() != null) {
                total += entry.getKey().getPrice() * entry.getValue();
            }
        }
        return total;
    }

    public void loadCartFromDatabaseList(List<CartItem> dbCartItems) {
        this.cartItems.clear();
        if (dbCartItems != null) {
            for (CartItem item : dbCartItems) {
                if (item.getProduct() != null) {
                    this.cartItems.put(item.getProduct(), item.getQuantity());
                }
            }
        }
    }

    public void mergeItem(Product product, int quantity) {
        if (product == null || quantity <= 0) {
            return;
        }
        boolean exists = false;
        for (Map.Entry<Product, Integer> entry : cartItems.entrySet()) {
            if (entry.getKey().getId() == product.getId()) {
                entry.setValue(entry.getValue() + quantity);
                exists = true;
                break;
            }
        }
        if (!exists) {
            cartItems.put(product, quantity);
        }
    }
}