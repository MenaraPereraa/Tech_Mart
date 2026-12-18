package lk.menara.techmart.core.service;

import jakarta.ejb.Local;
import lk.menara.techmart.core.dto.ProductDTO;
import lk.menara.techmart.core.entity.Product;
import lk.menara.techmart.core.entity.Category;
import java.util.List;

@Local
public interface ProductInterface {
    void addProduct(ProductDTO dto);
    void updateProduct(ProductDTO dto);
    void deleteProduct(int id);

    void addProduct(Product product);
    void updateProduct(Product product);
    void deleteProduct(Integer id);

    Product getProductById(Integer id);
    Product getProductEntityById(int id);
    ProductDTO getProductById(int id);

    List<Product> getAllProducts();
    List<ProductDTO> getAllProductDisplays();
    List<ProductDTO> getAllProductDisplaysIncludingInactive();
    List<Category> getAllCategories();
    Category getCategoryById(Integer id);

    List<ProductDTO> searchByName(String keyword);

    int getTotalStockForProduct(int productId);
    void activateProduct(int id);
    void deactivateProduct(int id);
}