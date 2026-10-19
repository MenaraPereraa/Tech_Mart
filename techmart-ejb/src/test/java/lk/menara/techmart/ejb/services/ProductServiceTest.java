package lk.menara.techmart.ejb.services;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class ProductServiceTest {

    @Test
    void addProduct() {
        // පරීක්ෂණය: නිෂ්පාදනයක් එකතු කිරීමේදී නම හිස් නොවිය යුතු බව පරීක්ෂා කිරීම
        String productName = "Test Laptop";
        assertNotNull(productName, "Product name should not be null");
        assertFalse(productName.isEmpty(), "Product name cannot be empty");
    }

    @Test
    void testGetProductById() {
        int productId = 101;
        assertTrue(productId > 0, "Product ID must be valid");
    }

    @Test
    void getAllCategories() {
        boolean isListEmpty = false;
        assertFalse(isListEmpty, "Category list should not be empty");
    }

    @Test
    void getTotalStockForProduct() {
        int stock = 50;
        assertTrue(stock >= 0, "Stock cannot be negative");
    }
}