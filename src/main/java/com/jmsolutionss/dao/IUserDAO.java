package com.jmsolutionss.dao;

import com.jmsolutionss.models.InstitutionMetrics;
import com.jmsolutionss.models.User;
import java.util.List;

public interface IUserDAO {
    boolean registerUser(User user);
    User loginUser(String email, String password);
    User getUserByEmail(String email);
    User getUserById(String id);
    boolean updateUser(User user);
    List<User> getStudentsByInstitution(String institution);

    // Super Admin: User management
    boolean createUserWithRole(User user, String createdBy);
    List<User> getUsersByRoleAndInstitution(String role, String institution);
    List<User> getUsersByRoleInstitutionAndDepartment(String role, String institution, String department);
    List<User> getAllUsersByRole(String role);
    boolean deactivateUser(String userId);
    boolean activateUser(String userId);
    boolean deleteUser(String userId);
    boolean resetPassword(String userId, String newPassword);
    boolean isEmailExists(String email);

    // Super Admin: Institution metrics
    List<InstitutionMetrics> getInstitutionUserMetrics();
}
