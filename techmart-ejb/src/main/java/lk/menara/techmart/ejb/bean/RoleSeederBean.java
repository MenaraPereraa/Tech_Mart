package lk.menara.techmart.ejb.bean;

import jakarta.annotation.PostConstruct;
import jakarta.ejb.Singleton;
import jakarta.ejb.Startup;
import jakarta.ejb.TransactionAttribute;
import jakarta.ejb.TransactionAttributeType;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.menara.techmart.core.entity.Role;

import java.util.List;


@Singleton
@Startup
public class RoleSeederBean {

    @PersistenceContext(unitName = "TechMartPU")
    private EntityManager em;

    @PostConstruct
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public void seedRoles() {
        try {
            insertRoleIfMissing("ADMIN");
            insertRoleIfMissing("BUYER");
            insertRoleIfMissing("SELLER");
            insertRoleIfMissing("WAREHOUSE_ADMIN");
            System.out.println("=== Roles Seeded Successfully ===");
        } catch (Exception e) {
            System.err.println("Error while seeding roles: " + e.getMessage());
        }
    }

    private void insertRoleIfMissing(String roleName) {
        List<Role> roles = em.createQuery(
                        "SELECT r FROM Role r WHERE r.roleName = :name", Role.class)
                .setParameter("name", roleName)
                .getResultList();

        if (roles.isEmpty()) {
            em.persist(new Role(roleName));
        }
    }
}