package com.jmsolutionss.dao;

import com.jmsolutionss.models.InstitutionMetrics;
import com.jmsolutionss.models.User;
import com.jmsolutionss.utils.PasswordUtils;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class UserDAO implements IUserDAO {

    /**
     * Maps a single ResultSet row to a User object.
     * Centralises column-to-field mapping so changes only need to happen once.
     */
    private User mapRow(ResultSet rs) throws SQLException {
        User user = new User();
        user.setId(rs.getString("id"));
        user.setName(rs.getString("name"));
        user.setEmail(rs.getString("email"));
        user.setRole(rs.getString("role"));
        user.setAvatar(rs.getString("avatar"));
        user.setInstitution(rs.getString("institution"));
        user.setDepartment(rs.getString("department"));
        try {
            String deptName = rs.getString("department_name");
            user.setDepartmentName(deptName != null ? deptName : rs.getString("department"));
        } catch (SQLException e) {
            user.setDepartmentName(rs.getString("department"));
        }
        user.setProfileCompleteness(rs.getInt("profile_completeness"));
        user.setCreatedAt(rs.getTimestamp("created_at"));
        try {
            user.setCourseId(rs.getString("course_id"));
        } catch (SQLException ignored) {}
        // Student identity fields — gracefully handle missing columns on older schemas
        try {
            user.setAdmissionNumber(rs.getString("admission_number"));
        } catch (SQLException ignored) {}
        try {
            user.setRegisterNumber(rs.getString("register_number"));
        } catch (SQLException ignored) {}
        // Super Admin fields — gracefully handle missing columns on older schemas
        try {
            user.setActive(rs.getBoolean("is_active"));
        } catch (SQLException ignored) {
            user.setActive(true);
        }
        try {
            user.setTempPassword(rs.getString("temp_password"));
        } catch (SQLException ignored) {}
        try {
            user.setCreatedBy(rs.getString("created_by"));
        } catch (SQLException ignored) {}
        return user;
    }

    public boolean registerUser(User user) {
        String sql = "INSERT INTO users (id, name, email, password, institution, department, course_id, admission_number, register_number) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            user.setId(UUID.randomUUID().toString());
            stmt.setString(1, user.getId());
            stmt.setString(2, user.getName());
            stmt.setString(3, user.getEmail());
            stmt.setString(4, PasswordUtils.hashPassword(user.getPassword()));
            stmt.setString(5, user.getInstitution());
            stmt.setString(6, user.getDepartment());
            stmt.setString(7, user.getCourseId());
            stmt.setString(8, user.getAdmissionNumber());
            stmt.setString(9, user.getRegisterNumber());

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public User loginUser(String email, String password) {
        String sql = "SELECT u.*, d.name AS department_name FROM users u LEFT JOIN departments d ON u.department = CAST(d.id AS CHAR) WHERE u.email = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, email);

            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                String storedHash = rs.getString("password");
                if (!PasswordUtils.verifyPassword(password, storedHash)) {
                    return null; // Password mismatch
                }

                User user = mapRow(rs);
                // Block deactivated accounts from logging in
                if (!user.isActive()) {
                    return null;
                }
                return user;
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return null;
    }

    @Override
    public User getUserByEmail(String email) {
        User user = null;
        String sql = "SELECT u.*, d.name AS department_name FROM users u LEFT JOIN departments d ON u.department = CAST(d.id AS CHAR) WHERE u.email = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, email);

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    user = new User();
                    user.setId(rs.getString("id"));
                    user.setName(rs.getString("name"));
                    user.setEmail(rs.getString("email"));
                    user.setRole(rs.getString("role"));
                    user.setInstitution(rs.getString("institution"));
                    user.setDepartment(rs.getString("department"));
                    user.setAvatar(rs.getString("avatar"));
                    user.setProfileCompleteness(rs.getInt("profile_completeness"));
                    user.setActive(rs.getBoolean("is_active"));
                }
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return user;
    }

    public User getUserById(String id) {
        String sql = "SELECT u.*, d.name AS department_name FROM users u LEFT JOIN departments d ON u.department = CAST(d.id AS CHAR) WHERE u.id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, id);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return mapRow(rs);
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return null;
    }

    public boolean updateUser(User user) {
        String sql = "UPDATE users SET name=?, email=?, institution=?, department=?, avatar=?, admission_number=?, register_number=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, user.getName());
            stmt.setString(2, user.getEmail());
            stmt.setString(3, user.getInstitution());
            stmt.setString(4, user.getDepartment());
            stmt.setString(5, user.getAvatar());
            stmt.setString(6, user.getAdmissionNumber());
            stmt.setString(7, user.getRegisterNumber());
            stmt.setString(8, user.getId());

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public List<User> getStudentsByInstitution(String institution) {
        List<User> list = new ArrayList<>();
        if (institution == null || institution.isEmpty()) return list;

        String sql = "SELECT u.*, d.name AS department_name FROM users u LEFT JOIN departments d ON u.department = CAST(d.id AS CHAR) WHERE u.institution = ? AND (u.role = 'user' OR u.role IS NULL) ORDER BY u.name ASC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, institution);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    // ========== SUPER ADMIN: USER MANAGEMENT ==========

    public boolean createUserWithRole(User user, String createdBy) {
        String sql = "INSERT INTO users (id, name, email, password, role, institution, department, admission_number, register_number, is_active, created_by) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, TRUE, ?)";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            user.setId(UUID.randomUUID().toString());
            stmt.setString(1, user.getId());
            stmt.setString(2, user.getName());
            stmt.setString(3, user.getEmail());
            stmt.setString(4, PasswordUtils.hashPassword(user.getPassword()));
            stmt.setString(5, user.getRole());
            stmt.setString(6, user.getInstitution());
            stmt.setString(7, user.getDepartment());
            stmt.setString(8, user.getAdmissionNumber());
            stmt.setString(9, user.getRegisterNumber());
            stmt.setString(10, createdBy);

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public List<User> getUsersByRoleAndInstitution(String role, String institution) {
        List<User> list = new ArrayList<>();
        if (institution == null || institution.isEmpty()) return list;

        String sql = "SELECT u.*, d.name AS department_name FROM users u LEFT JOIN departments d ON u.department = CAST(d.id AS CHAR) WHERE u.role = ? AND u.institution = ? ORDER BY u.name ASC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, role);
            stmt.setString(2, institution);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public List<User> getUsersByRoleInstitutionAndDepartment(String role, String institution, String department) {
        List<User> list = new ArrayList<>();
        if (institution == null || department == null) return list;

        String sql = "SELECT u.*, d.name AS department_name FROM users u " +
                     "LEFT JOIN departments d ON u.department = CAST(d.id AS CHAR) " +
                     "WHERE u.role = ? AND u.institution = ? " +
                     "AND (u.department = ? OR u.department = (SELECT name FROM departments WHERE CAST(id AS CHAR) = ?) OR u.department = (SELECT CAST(id AS CHAR) FROM departments WHERE name = ? LIMIT 1)) " +
                     "ORDER BY u.name ASC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, role);
            stmt.setString(2, institution);
            stmt.setString(3, department);
            stmt.setString(4, department);
            stmt.setString(5, department);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public List<User> getAllUsersByRole(String role) {
        List<User> list = new ArrayList<>();
        String sql = "SELECT u.*, d.name AS department_name FROM users u LEFT JOIN departments d ON u.department = CAST(d.id AS CHAR) WHERE u.role = ? ORDER BY u.name ASC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, role);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public boolean deactivateUser(String userId) {
        String sql = "UPDATE users SET is_active = FALSE WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, userId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public boolean activateUser(String userId) {
        String sql = "UPDATE users SET is_active = TRUE WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, userId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public boolean deleteUser(String userId) {
        String sql = "DELETE FROM users WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, userId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public boolean resetPassword(String userId, String newPassword) {
        String sql = "UPDATE users SET password = ?, temp_password = NULL WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, PasswordUtils.hashPassword(newPassword));
            stmt.setString(2, userId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public boolean isEmailExists(String email) {
        String sql = "SELECT COUNT(*) FROM users WHERE email = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, email);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return false;
    }

    // ========== SUPER ADMIN: INSTITUTION METRICS ==========

    /**
     * Returns per-institution user-count breakdowns (students, teachers, admins)
     * using a single GROUP BY query with conditional aggregation.
     */
    public List<InstitutionMetrics> getInstitutionUserMetrics() {
        List<InstitutionMetrics> list = new ArrayList<>();
        String sql = "SELECT institution, " +
                     "SUM(CASE WHEN role = 'user' OR role IS NULL THEN 1 ELSE 0 END) AS student_count, " +
                     "SUM(CASE WHEN role = 'teacher' THEN 1 ELSE 0 END) AS teacher_count, " +
                     "SUM(CASE WHEN role = 'academic_admin' THEN 1 ELSE 0 END) AS admin_count " +
                     "FROM users WHERE institution IS NOT NULL AND institution != '' AND role != 'super_admin' " +
                     "GROUP BY institution ORDER BY institution";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                InstitutionMetrics m = new InstitutionMetrics(rs.getString("institution"));
                m.setStudentCount(rs.getInt("student_count"));
                m.setTeacherCount(rs.getInt("teacher_count"));
                m.setAdminCount(rs.getInt("admin_count"));
                list.add(m);
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }
}
