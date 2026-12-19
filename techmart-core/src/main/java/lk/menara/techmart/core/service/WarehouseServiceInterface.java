package lk.menara.techmart.core.service;

import jakarta.ejb.Local;
import lk.menara.techmart.core.dto.StockMovementCountsDTO;
import lk.menara.techmart.core.entity.Product;
import lk.menara.techmart.core.entity.StockMovement;
import lk.menara.techmart.core.entity.Warehouse;

import java.util.List;

@Local
public interface WarehouseServiceInterface {
    void addWarehouse(Warehouse warehouse);
    void updateWarehouse(Warehouse warehouse);
    void toggleWarehouseStatus(Integer id, boolean status);
    Warehouse getWarehouseById(Integer id);
    List<Warehouse> getAllWarehouses();

    void recordMovement(Product p, Warehouse w, int qty, String type, String remark);
    List<StockMovement> getAllStockMovements();
    List<StockMovement> getRecentStockMovements(int maxResults);
    StockMovementCountsDTO getStockMovementCounts();
}