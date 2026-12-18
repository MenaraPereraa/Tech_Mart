package lk.menara.techmart.ejb.bean;

import lk.menara.techmart.core.entity.Staff;
import lk.menara.techmart.core.service.StaffServiceInterface;
import org.mindrot.jbcrypt.BCrypt;

import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.NoResultException;
import jakarta.persistence.PersistenceContext;

@Stateless
public class StaffServiceBean implements StaffServiceInterface {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @Override
    public java.util.List<Staff> getAllStaff() {
        return em.createQuery(
                        "SELECT s FROM Staff s JOIN FETCH s.role ORDER BY s.id", Staff.class)
                .getResultList();
    }

    @Override
    public Staff authenticate(String username, String password) {
        try {
            Staff staff = em.createQuery("SELECT s FROM Staff s WHERE s.username = :username", Staff.class)
                    .setParameter("username", username)
                    .getSingleResult();

            if (staff != null && BCrypt.checkpw(password, staff.getPassword())) {
                return staff;
            }
        } catch (NoResultException e) {
            return null;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
}