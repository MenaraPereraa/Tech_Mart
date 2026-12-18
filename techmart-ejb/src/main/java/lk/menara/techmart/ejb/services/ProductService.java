package lk.menara.techmart.ejb.services;

import jakarta.ejb.Stateless;
import jakarta.inject.Named;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.dto.ProductDTO;
import lk.menara.techmart.core.entity.Category;
import lk.menara.techmart.core.entity.Product;
import lk.menara.techmart.core.service.ProductInterface;

import java.util.ArrayList;
import java.util.List;

@Named("productService")
@Stateless
public class ProductService implements ProductInterface {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @Override
    public void addProduct(ProductDTO dto) {
        Product p = new Product();
        p.setTitle(dto.getTitle());
        p.setDescription(dto.getDescription());
        p.setBrand(dto.getBrand());
        p.setModel(dto.getModel());
        p.setWarrantyMonths(dto.getWarrantyMonths());
        p.setImagePath(dto.getImagePath());
        p.setPrice(dto.getPrice());
        p.setStock(dto.getStock());
        p.setActive(true);

        if (dto.getCategoryName() != null) {
            Category cat = em.createQuery(
                            "SELECT c FROM Category c WHERE c.name = :name", Category.class)
                    .setParameter("name", dto.getCategoryName())
                    .setMaxResults(1)
                    .getSingleResult();
            p.setCategory(cat);
        }

        em.persist(p);
    }

    @Override
    public void updateProduct(ProductDTO dto) {
        Product p = em.find(Product.class, dto.getId());
        if (p != null) {
            p.setTitle(dto.getTitle());
            p.setDescription(dto.getDescription());
            p.setBrand(dto.getBrand());
            p.setModel(dto.getModel());
            p.setWarrantyMonths(dto.getWarrantyMonths());

            if (dto.getPrice() != null) {
                p.setPrice(dto.getPrice());
            }

            if (dto.getStock() != null) {
                p.setStock(dto.getStock());
            }

            if (dto.getImagePath() != null && !dto.getImagePath().isBlank()) {
                p.setImagePath(dto.getImagePath());
            }

            if (dto.getCategoryName() != null && !dto.getCategoryName().isBlank()) {
                try {
                    Category cat = em.createQuery(
                                    "SELECT c FROM Category c WHERE c.name = :name", Category.class)
                            .setParameter("name", dto.getCategoryName())
                            .setMaxResults(1)
                            .getSingleResult();
                    p.setCategory(cat);
                } catch (Exception ignored) {}
            }

            em.merge(p);
        }
    }

    @Override
    public void deleteProduct(int id) {
        Product p = em.find(Product.class, id);
        if (p != null) {
            p.setActive(false);
            em.merge(p);
        }
    }

    @Override
    public void addProduct(Product product) {
        if (product != null) {
            em.persist(product);
        }
    }

    @Override
    public void updateProduct(Product product) {
        if (product != null) {
            em.merge(product);
        }
    }

    @Override
    public void deleteProduct(Integer id) {
        if (id != null) deleteProduct(id.intValue());
    }

    @Override
    public void activateProduct(int id) {
        Product p = em.find(Product.class, id);
        if (p != null) {
            p.setActive(true);
            em.merge(p);
        }
    }

    @Override
    public void deactivateProduct(int id) {
        Product p = em.find(Product.class, id);
        if (p != null) {
            p.setActive(false);
            em.merge(p);
        }
    }

    @Override
    public Product getProductById(Integer id) {
        return em.find(Product.class, id);
    }

    @Override
    public Product getProductEntityById(int id) {
        return em.find(Product.class, id);
    }

    @Override
    public ProductDTO getProductById(int id) {
        return convertToDTO(em.find(Product.class, id));
    }

    @Override
    public List<Product> getAllProducts() {
        return em.createQuery("SELECT p FROM Product p ORDER BY p.id DESC", Product.class).getResultList();
    }

    @Override
    public List<ProductDTO> getAllProductDisplays() {
        List<Product> products = em.createQuery(
                "SELECT p FROM Product p WHERE p.isActive = true ORDER BY p.id DESC",
                Product.class).getResultList();

        return convertToDTOs(products);
    }

    @Override
    public List<ProductDTO> getAllProductDisplaysIncludingInactive() {
        List<Product> products = em.createQuery(
                "SELECT p FROM Product p ORDER BY p.id DESC",
                Product.class).getResultList();

        return convertToDTOs(products);
    }

    private List<ProductDTO> convertToDTOs(List<Product> products) {
        List<ProductDTO> dtoList = new ArrayList<>();
        for (Product p : products) dtoList.add(convertToDTO(p));
        return dtoList;
    }
    @Override
    public List<Category> getAllCategories() {
        return em.createQuery("SELECT c FROM Category c", Category.class).getResultList();
    }

    @Override
    public Category getCategoryById(Integer id) {
        return em.find(Category.class, id);
    }

    @Override
    public List<ProductDTO> searchByName(String keyword) {
        List<Product> products = em.createQuery(
                        "SELECT p FROM Product p WHERE p.title LIKE :keyword AND p.isActive = true ORDER BY p.id DESC",
                        Product.class)
                .setParameter("keyword", "%" + keyword + "%")
                .getResultList();
        List<ProductDTO> dtoList = new ArrayList<>();
        for (Product p : products) dtoList.add(convertToDTO(p));
        return dtoList;
    }

    @Override
    public int getTotalStockForProduct(int productId) {
        Long total = em.createQuery(
                        "SELECT SUM(ws.stock) FROM WarehouseStock ws WHERE ws.product.id = :pid", Long.class)
                .setParameter("pid", productId)
                .getSingleResult();
        return total != null ? total.intValue() : 0;
    }

    private ProductDTO convertToDTO(Product product) {
        if (product == null) return null;
        ProductDTO dto = new ProductDTO();
        dto.setId(product.getId());
        dto.setTitle(product.getTitle());
        dto.setDescription(product.getDescription());
        dto.setBrand(product.getBrand());
        dto.setModel(product.getModel());
        dto.setWarrantyMonths(product.getWarrantyMonths());
        dto.setImagePath(product.getImagePath());
        dto.setPrice(product.getPrice());
        dto.setStock(product.getStock());
        dto.setActive(product.isActive());
        dto.setCategoryName(product.getCategory() != null ? product.getCategory().getName() : "N/A");
        return dto;
    }
}