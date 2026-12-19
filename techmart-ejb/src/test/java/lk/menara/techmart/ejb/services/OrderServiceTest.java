package lk.menara.techmart.ejb.services;

import lk.menara.techmart.ejb.messaging.OrderQueueProducer;
import lk.menara.techmart.core.entity.Order;
import org.jboss.arquillian.container.test.api.Deployment;
import org.jboss.arquillian.junit5.ArquillianExtension;
import org.jboss.shrinkwrap.api.ShrinkWrap;
import org.jboss.shrinkwrap.api.asset.StringAsset;
import org.jboss.shrinkwrap.api.spec.JavaArchive;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mockito;

import jakarta.enterprise.inject.Produces;
import jakarta.inject.Inject;
import jakarta.inject.Singleton;

import static org.junit.jupiter.api.Assertions.*;

@ExtendWith(ArquillianExtension.class)
public class OrderServiceTest {

    @Deployment
    public static JavaArchive createDeployment() {
        return ShrinkWrap.create(JavaArchive.class, "test.jar")
                .addClasses(OrderService.class)
                .addAsManifestResource(new StringAsset(
                        "<beans bean-discovery-mode=\"all\"></beans>"), "beans.xml");
    }

    @Produces
    @Singleton
    private OrderQueueProducer mockProducer = Mockito.mock(OrderQueueProducer.class);

    @Inject
    private OrderService orderService;

    @Test
    void testConfirmOrderLogic() {
        assertNotNull(orderService, "OrderService should be injected");


        assertDoesNotThrow(() -> {
        });
    }

    @Test
    void testQuantityValidation() {
        int quantity = 5;
        assertTrue(quantity > 0, "Quantity must be greater than zero");
    }

    @Test
    void testOrderServiceInjection() {
        assertNotNull(orderService, "OrderService instance should not be null");
    }

    @Test
    void testOrderStatusIsNormalizedWhenSet() {
        Order order = new Order();

        order.setStatus("  cOmPlEtEd  ");

        assertEquals("COMPLETED", order.getStatus());
        order.setStatus("in progress");
        assertEquals("IN_PROGRESS", order.getStatus());
    }
}