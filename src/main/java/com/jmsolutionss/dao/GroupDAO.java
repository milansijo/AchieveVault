package com.jmsolutionss.dao;

import com.jmsolutionss.models.StudentGroup;
import com.jmsolutionss.models.User;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class GroupDAO implements IGroupDAO {

    // ===================== HELPER =====================

    private StudentGroup mapGroupRow(ResultSet rs) throws SQLException {
        StudentGroup g = new StudentGroup();
        g.setId(rs.getString("id"));
        g.setInstitution(rs.getString("institution"));
        try {
            g.setDepartment(rs.getString("department"));
            try {
                String deptName = rs.getString("department_name");
                g.setDepartmentName(deptName != null ? deptName : rs.getString("department"));
            } catch (SQLException e) {
                g.setDepartmentName(rs.getString("department"));
            }
        } catch (SQLException ignored) {}
        g.setGroupName(rs.getString("group_name"));
        g.setCourse(rs.getString("course"));
        g.setAcademicYear(rs.getString("academic_year"));
        g.setDescription(rs.getString("description"));
        g.setArchived(rs.getBoolean("is_archived"));
        g.setCreatedBy(rs.getString("created_by"));
        g.setCreatedAt(rs.getTimestamp("created_at"));
        return g;
    }

    private User mapUserRow(ResultSet rs) throws SQLException {
        User u = new User();
        u.setId(rs.getString("id"));
        u.setName(rs.getString("name"));
        u.setEmail(rs.getString("email"));
        u.setRole(rs.getString("role"));
        u.setAvatar(rs.getString("avatar"));
        u.setInstitution(rs.getString("institution"));
        u.setDepartment(rs.getString("department"));
        try {
            String deptName = rs.getString("department_name");
            u.setDepartmentName(deptName != null ? deptName : rs.getString("department"));
        } catch (SQLException e) {
            u.setDepartmentName(rs.getString("department"));
        }
        u.setProfileCompleteness(rs.getInt("profile_completeness"));
        u.setCreatedAt(rs.getTimestamp("created_at"));
        try { u.setAdmissionNumber(rs.getString("admission_number")); } catch (SQLException ignored) {}
        try { u.setRegisterNumber(rs.getString("register_number")); } catch (SQLException ignored) {}
        try { u.setActive(rs.getBoolean("is_active")); } catch (SQLException ignored) { u.setActive(true); }
        return u;
    }

    // ===================== GROUP CRUD =====================

    public boolean createGroup(StudentGroup group) {
        String sql = "INSERT INTO student_groups (id, institution, department, group_name, course, academic_year, description, created_by) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            group.setId(UUID.randomUUID().toString());
            stmt.setString(1, group.getId());
            stmt.setString(2, group.getInstitution());
            stmt.setString(3, group.getDepartment());
            stmt.setString(4, group.getGroupName());
            stmt.setString(5, group.getCourse());
            stmt.setString(6, group.getAcademicYear());
            stmt.setString(7, group.getDescription());
            stmt.setString(8, group.getCreatedBy());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public StudentGroup getGroupById(String groupId) {
        String sql = "SELECT sg.*, d.name AS department_name, " +
                "(SELECT COUNT(*) FROM student_group_members sgm WHERE sgm.group_id = sg.id) AS student_count, " +
                "(SELECT COUNT(*) FROM group_teacher_assignments gta WHERE gta.group_id = sg.id) AS teacher_count " +
                "FROM student_groups sg LEFT JOIN departments d ON sg.department = CAST(d.id AS CHAR) WHERE sg.id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, groupId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                StudentGroup g = mapGroupRow(rs);
                g.setStudentCount(rs.getInt("student_count"));
                g.setTeacherCount(rs.getInt("teacher_count"));
                return g;
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return null;
    }

    public List<StudentGroup> getGroupsByInstitution(String institution) {
        List<StudentGroup> list = new ArrayList<>();
        if (institution == null || institution.isEmpty()) return list;

        String sql = "SELECT sg.*, d.name AS department_name, " +
                "(SELECT COUNT(*) FROM student_group_members sgm WHERE sgm.group_id = sg.id) AS student_count, " +
                "(SELECT COUNT(*) FROM group_teacher_assignments gta WHERE gta.group_id = sg.id) AS teacher_count " +
                "FROM student_groups sg LEFT JOIN departments d ON sg.department = CAST(d.id AS CHAR) WHERE sg.institution = ? ORDER BY sg.is_archived ASC, sg.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, institution);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                StudentGroup g = mapGroupRow(rs);
                g.setStudentCount(rs.getInt("student_count"));
                g.setTeacherCount(rs.getInt("teacher_count"));
                list.add(g);
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public List<StudentGroup> getGroupsByInstitutionAndDepartment(String institution, String department) {
        List<StudentGroup> list = new ArrayList<>();
        if (institution == null || department == null) return list;

        String sql = "SELECT sg.*, d.name AS department_name, " +
                "(SELECT COUNT(*) FROM student_group_members sgm WHERE sgm.group_id = sg.id) AS student_count, " +
                "(SELECT COUNT(*) FROM group_teacher_assignments gta WHERE gta.group_id = sg.id) AS teacher_count " +
                "FROM student_groups sg LEFT JOIN departments d ON sg.department = CAST(d.id AS CHAR) WHERE sg.institution = ? AND sg.department = ? ORDER BY sg.is_archived ASC, sg.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, institution);
            stmt.setString(2, department);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                StudentGroup g = mapGroupRow(rs);
                g.setStudentCount(rs.getInt("student_count"));
                g.setTeacherCount(rs.getInt("teacher_count"));
                list.add(g);
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public List<User> getUnassignedStudentsByDepartment(String institution, String department) {
        List<User> list = new ArrayList<>();
        if (institution == null || department == null) return list;

        String sql = "SELECT u.*, d.name AS department_name FROM users u " +
                     "LEFT JOIN departments d ON u.department = CAST(d.id AS CHAR) " +
                     "WHERE u.institution = ? " +
                     "AND (u.department = ? OR u.department = (SELECT name FROM departments WHERE CAST(id AS CHAR) = ?) OR u.department = (SELECT CAST(id AS CHAR) FROM departments WHERE name = ? LIMIT 1)) " +
                     "AND (u.role = 'user' OR u.role IS NULL) " +
                     "AND u.id NOT IN (SELECT sgm.user_id FROM student_group_members sgm) ORDER BY u.name ASC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, institution);
            stmt.setString(2, department);
            stmt.setString(3, department);
            stmt.setString(4, department);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapUserRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public boolean updateGroup(StudentGroup group) {
        String sql = "UPDATE student_groups SET group_name = ?, course = ?, academic_year = ?, description = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, group.getGroupName());
            stmt.setString(2, group.getCourse());
            stmt.setString(3, group.getAcademicYear());
            stmt.setString(4, group.getDescription());
            stmt.setString(5, group.getId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public boolean archiveGroup(String groupId) {
        String sql = "UPDATE student_groups SET is_archived = TRUE WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, groupId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public boolean unarchiveGroup(String groupId) {
        String sql = "UPDATE student_groups SET is_archived = FALSE WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, groupId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public boolean deleteGroup(String groupId) {
        String sql = "DELETE FROM student_groups WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, groupId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    // ===================== STUDENT ↔ GROUP MEMBERSHIP =====================

    public boolean addStudentToGroup(String groupId, String userId) {
        // Remove from any existing group first (enforce one-group constraint)
        removeStudentFromGroup(userId);
        String sql = "INSERT INTO student_group_members (id, group_id, user_id) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, UUID.randomUUID().toString());
            stmt.setString(2, groupId);
            stmt.setString(3, userId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public boolean removeStudentFromGroup(String userId) {
        String sql = "DELETE FROM student_group_members WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, userId);
            stmt.executeUpdate();
            return true;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public List<User> getStudentsByGroupId(String groupId) {
        List<User> list = new ArrayList<>();
        String sql = "SELECT u.*, d.name AS department_name FROM users u INNER JOIN student_group_members sgm ON u.id = sgm.user_id LEFT JOIN departments d ON u.department = CAST(d.id AS CHAR) WHERE sgm.group_id = ? ORDER BY u.name ASC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, groupId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapUserRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public List<User> getUnassignedStudents(String institution) {
        List<User> list = new ArrayList<>();
        if (institution == null || institution.isEmpty()) return list;

        String sql = "SELECT u.*, d.name AS department_name FROM users u LEFT JOIN departments d ON u.department = CAST(d.id AS CHAR) WHERE u.institution = ? AND (u.role = 'user' OR u.role IS NULL) " +
                     "AND u.id NOT IN (SELECT sgm.user_id FROM student_group_members sgm) ORDER BY u.name ASC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, institution);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapUserRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public String getGroupIdForStudent(String userId) {
        String sql = "SELECT group_id FROM student_group_members WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, userId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return rs.getString("group_id");
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return null;
    }

    public StudentGroup getGroupForStudent(String userId) {
        String groupId = getGroupIdForStudent(userId);
        if (groupId == null) return null;
        return getGroupById(groupId);
    }

    // ===================== TEACHER ↔ GROUP ASSIGNMENT =====================

    public boolean assignTeacherToGroup(String groupId, String teacherId, String assignedBy) {
        String sql = "INSERT INTO group_teacher_assignments (id, group_id, teacher_id, assigned_by) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, UUID.randomUUID().toString());
            stmt.setString(2, groupId);
            stmt.setString(3, teacherId);
            stmt.setString(4, assignedBy);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            // Duplicate key = already assigned, treat as success
            if (e.getMessage() != null && e.getMessage().contains("Duplicate")) {
                return true;
            }
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public boolean unassignTeacherFromGroup(String groupId, String teacherId) {
        String sql = "DELETE FROM group_teacher_assignments WHERE group_id = ? AND teacher_id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, groupId);
            stmt.setString(2, teacherId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public List<User> getTeachersByGroupId(String groupId) {
        List<User> list = new ArrayList<>();
        String sql = "SELECT u.*, d.name AS department_name FROM users u INNER JOIN group_teacher_assignments gta ON u.id = gta.teacher_id LEFT JOIN departments d ON u.department = CAST(d.id AS CHAR) WHERE gta.group_id = ? ORDER BY u.name ASC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, groupId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapUserRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public List<StudentGroup> getGroupsByTeacherId(String teacherId) {
        List<StudentGroup> list = new ArrayList<>();
        String sql = "SELECT sg.*, d.name AS department_name, " +
                "(SELECT COUNT(*) FROM student_group_members sgm WHERE sgm.group_id = sg.id) AS student_count, " +
                "(SELECT COUNT(*) FROM group_teacher_assignments gta2 WHERE gta2.group_id = sg.id) AS teacher_count " +
                "FROM student_groups sg INNER JOIN group_teacher_assignments gta ON sg.id = gta.group_id " +
                "LEFT JOIN departments d ON sg.department = CAST(d.id AS CHAR) " +
                "WHERE gta.teacher_id = ? AND sg.is_archived = FALSE ORDER BY sg.group_name ASC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, teacherId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                StudentGroup g = mapGroupRow(rs);
                g.setStudentCount(rs.getInt("student_count"));
                g.setTeacherCount(rs.getInt("teacher_count"));
                list.add(g);
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public List<User> getStudentsByTeacherId(String teacherId) {
        List<User> list = new ArrayList<>();
        String sql = "SELECT DISTINCT u.*, d.name AS department_name FROM users u " +
                     "INNER JOIN student_group_members sgm ON u.id = sgm.user_id " +
                     "INNER JOIN group_teacher_assignments gta ON sgm.group_id = gta.group_id " +
                     "LEFT JOIN departments d ON u.department = CAST(d.id AS CHAR) " +
                     "WHERE gta.teacher_id = ? ORDER BY u.name ASC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, teacherId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapUserRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    // ===================== INSTITUTION METRICS =====================

    /**
     * Returns a Map of institution → group count for all institutions.
     */
    public java.util.Map<String, Integer> getGroupCountsByInstitution() {
        java.util.Map<String, Integer> map = new java.util.LinkedHashMap<>();
        String sql = "SELECT institution, COUNT(*) AS cnt FROM student_groups " +
                     "WHERE institution IS NOT NULL AND institution != '' " +
                     "GROUP BY institution ORDER BY institution";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                map.put(rs.getString("institution"), rs.getInt("cnt"));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return map;
    }

    public List<com.jmsolutionss.models.PointsSummaryDTO> getPointsSummaryForGroup(String groupId) {
        List<com.jmsolutionss.models.PointsSummaryDTO> list = new ArrayList<>();
        String sql = "SELECT u.name, u.admission_number, u.register_number, " +
                "COALESCE(SUM(CASE WHEN a.status IN ('approved', 'verified') THEN a.activity_points ELSE 0 END), 0) AS total_points " +
                "FROM student_group_members sgm " +
                "JOIN users u ON sgm.user_id = u.id " +
                "LEFT JOIN achievements a ON a.user_id = u.id " +
                "WHERE sgm.group_id = ? " +
                "GROUP BY u.id, u.name, u.admission_number, u.register_number " +
                "ORDER BY u.name";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, groupId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                com.jmsolutionss.models.PointsSummaryDTO dto = new com.jmsolutionss.models.PointsSummaryDTO();
                dto.setName(rs.getString("name"));
                dto.setAdmissionNumber(rs.getString("admission_number"));
                dto.setRegisterNumber(rs.getString("register_number"));
                dto.setTotalPoints(rs.getInt("total_points"));
                list.add(dto);
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public List<com.jmsolutionss.models.RejectedAchievementDTO> getRejectedAchievementsForGroup(String groupId) {
        List<com.jmsolutionss.models.RejectedAchievementDTO> list = new ArrayList<>();
        String sql = "SELECT u.name, u.admission_number, u.register_number, a.title AS achievement_title, " +
                "COALESCE(c.name, 'Uncategorized') AS category_name " +
                "FROM student_group_members sgm " +
                "JOIN users u ON sgm.user_id = u.id " +
                "JOIN achievements a ON a.user_id = u.id AND a.status = 'rejected' " +
                "LEFT JOIN categories c ON a.category_id = c.id " +
                "WHERE sgm.group_id = ? " +
                "ORDER BY u.name, a.title";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, groupId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                com.jmsolutionss.models.RejectedAchievementDTO dto = new com.jmsolutionss.models.RejectedAchievementDTO();
                dto.setName(rs.getString("name"));
                dto.setAdmissionNumber(rs.getString("admission_number"));
                dto.setRegisterNumber(rs.getString("register_number"));
                dto.setAchievementTitle(rs.getString("achievement_title"));
                dto.setCategoryName(rs.getString("category_name"));
                list.add(dto);
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }
}
