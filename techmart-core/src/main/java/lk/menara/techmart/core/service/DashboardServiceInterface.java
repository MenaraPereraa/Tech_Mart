package lk.menara.techmart.core.service;

import jakarta.ejb.Local;
import lk.menara.techmart.core.dto.DashboardStatsDTO;


@Local
public interface DashboardServiceInterface {
    DashboardStatsDTO getDashboardStats();
    DashboardStatsDTO getDashboardStats(String role);
}
