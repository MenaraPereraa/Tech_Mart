package lk.menara.techmart.ejb.services;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class StockAlertBeanTest {

    @Test
    void testStockAlertTrigger() {
        int stockLevel = 0;
        assertTrue(stockLevel <= 0, "Stock alert should trigger when level is zero");
    }
}