package lk.menara.techmart.ejb.services;

import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.entity.Payment;
import lk.menara.techmart.core.service.PaymentServiceInterface;

@Stateless
public class PaymentService implements PaymentServiceInterface {
    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @Override
    public void savePayment(Payment payment) {
        em.persist(payment);
    }
}