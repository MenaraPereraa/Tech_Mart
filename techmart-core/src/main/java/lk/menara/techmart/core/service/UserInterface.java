package lk.menara.techmart.core.service;

import jakarta.ejb.Remote;
import lk.menara.techmart.core.dto.UserDTO;
import java.util.List;

@Remote
public interface UserInterface {
    UserDTO getUserById(Long id);
    void addUser(UserDTO userDTO);
    void updateUser(UserDTO userDTO);
    void deleteUser(Long id);
    List<UserDTO> getUsers();
}