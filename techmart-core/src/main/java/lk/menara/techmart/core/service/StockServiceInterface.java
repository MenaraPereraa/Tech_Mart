package lk.menara.techmart.core.service;

import jakarta.ejb.Local;
import lk.menara.techmart.core.entity.WarehouseStock;

import java.util.List;


@Local
public interface StockServiceInterface {
    void addStockBatch(WarehouseStock stock);
    List<WarehouseStock> getAllStockBatches();
    List<WarehouseStock> getStockBatchesForReport();
}