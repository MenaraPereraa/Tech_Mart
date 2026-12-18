package lk.menara.techmart.core.service;

import jakarta.ejb.Local;
import lk.menara.techmart.core.entity.Staff;

@Local
public interface StaffServiceInterface {
    Staff authenticate(String username, String password);
    java.util.List<Staff> getAllStaff();
}