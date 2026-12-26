package com.jmsolutionss.dao;

import com.jmsolutionss.models.ActivityPointLog;
import com.jmsolutionss.models.ActivityPointRule;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class PointRuleDAO implements IPointRuleDAO {

    // ===================== POINT RULES =====================

    public List<ActivityPointRule> getRulesByGroupId(String groupId) {
        List<ActivityPointRule> list = new ArrayList<>();
        String sql = "SELECT apr.*, c.name AS category_name, sg.group_name " +
                     "FROM activity_point_rules apr " +
                     "INNER JOIN categories c ON apr.category_id = c.id " +
                     "INNER JOIN student_groups sg ON apr.group_id = sg.id " +
                     "WHERE apr.group_id = ? ORDER BY c.name ASC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, groupId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapRuleRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public List<ActivityPointRule> getAllRulesByInstitution(String institution) {
        List<ActivityPointRule> list = new ArrayList<>();
        String sql = "SELECT apr.*, c.name AS category_name, sg.group_name " +
                     "FROM activity_point_rules apr " +
                     "INNER JOIN categories c ON apr.category_id = c.id " +
                     "INNER JOIN student_groups sg ON apr.group_id = sg.id " +
                     "WHERE sg.institution = ? ORDER BY sg.group_name, c.name";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, institution);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapRuleRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public ActivityPointRule getRuleByGroupAndCategory(String groupId, String categoryId) {
        String sql = "SELECT apr.*, c.name AS category_name, sg.group_name " +
                     "FROM activity_point_rules apr " +
                     "INNER JOIN categories c ON apr.category_id = c.id " +
                     "INNER JOIN student_groups sg ON apr.group_id = sg.id " +
                     "WHERE apr.group_id = ? AND apr.category_id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, groupId);
            stmt.setString(2, categoryId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return mapRuleRow(rs);
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return null;
    }

    public boolean saveOrUpdateRule(ActivityPointRule rule) {
        // Use INSERT ... ON DUPLICATE KEY UPDATE for upsert
        String sql = "INSERT INTO activity_point_rules (id, group_id, category_id, point_value, first_prize_points, second_prize_points, third_prize_points, updated_by) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?) " +
                     "ON DUPLICATE KEY UPDATE point_value = VALUES(point_value), first_prize_points = VALUES(first_prize_points), second_prize_points = VALUES(second_prize_points), third_prize_points = VALUES(third_prize_points), updated_by = VALUES(updated_by)";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, rule.getId() != null ? rule.getId() : UUID.randomUUID().toString());
            stmt.setString(2, rule.getGroupId());
            stmt.setString(3, rule.getCategoryId());
            stmt.setInt(4, rule.getPointValue());
            if (rule.getFirstPrizePoints() != null) stmt.setInt(5, rule.getFirstPrizePoints()); else stmt.setNull(5, Types.INTEGER);
            if (rule.getSecondPrizePoints() != null) stmt.setInt(6, rule.getSecondPrizePoints()); else stmt.setNull(6, Types.INTEGER);
            if (rule.getThirdPrizePoints() != null) stmt.setInt(7, rule.getThirdPrizePoints()); else stmt.setNull(7, Types.INTEGER);
            stmt.setString(8, rule.getUpdatedBy());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public boolean batchSaveRules(List<ActivityPointRule> rules) {
        String sql = "INSERT INTO activity_point_rules (id, group_id, category_id, point_value, first_prize_points, second_prize_points, third_prize_points, updated_by) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?) " +
                     "ON DUPLICATE KEY UPDATE point_value = VALUES(point_value), first_prize_points = VALUES(first_prize_points), second_prize_points = VALUES(second_prize_points), third_prize_points = VALUES(third_prize_points), updated_by = VALUES(updated_by)";
        Connection conn = null;
        PreparedStatement stmt = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);
            stmt = conn.prepareStatement(sql);

            for (ActivityPointRule rule : rules) {
                stmt.setString(1, rule.getId() != null ? rule.getId() : UUID.randomUUID().toString());
                stmt.setString(2, rule.getGroupId());
                stmt.setString(3, rule.getCategoryId());
                stmt.setInt(4, rule.getPointValue());
                if (rule.getFirstPrizePoints() != null) stmt.setInt(5, rule.getFirstPrizePoints()); else stmt.setNull(5, Types.INTEGER);
                if (rule.getSecondPrizePoints() != null) stmt.setInt(6, rule.getSecondPrizePoints()); else stmt.setNull(6, Types.INTEGER);
                if (rule.getThirdPrizePoints() != null) stmt.setInt(7, rule.getThirdPrizePoints()); else stmt.setNull(7, Types.INTEGER);
                stmt.setString(8, rule.getUpdatedBy());
                stmt.addBatch();
            }
            stmt.executeBatch();
            conn.commit();
            return true;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) { System.err.println("Error: " + ex.getMessage()); }
            }
            return false;
        } finally {
            if (stmt != null) { try { stmt.close(); } catch (SQLException ignored) {} }
            if (conn != null) { try { conn.setAutoCommit(true); conn.close(); } catch (SQLException ignored) {} }
        }
    }

    // ===================== AUTOMATIC POINT LOOKUP =====================

    /**
     * Looks up the configured point value for a student's group and a given category.
     * Returns 0 if no rule is found (student not in a group, or no rule configured).
     */
    public int getPointsForStudentAchievement(String studentUserId, String categoryId) {
        ActivityPointRule rule = getRuleForStudentAchievement(studentUserId, categoryId);
        return rule != null ? rule.getPointValue() : 0;
    }

    public ActivityPointRule getRuleForStudentAchievement(String studentUserId, String categoryId) {
        String sql = "SELECT apr.*, null AS group_name, null AS category_name FROM activity_point_rules apr " +
                     "INNER JOIN student_group_members sgm ON apr.group_id = sgm.group_id " +
                     "WHERE sgm.user_id = ? AND apr.category_id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, studentUserId);
            stmt.setString(2, categoryId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return mapRuleRow(rs);
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return null;
    }

    // ===================== AUDIT LOG =====================

    public boolean logPointAssignment(ActivityPointLog log) {
        String sql = "INSERT INTO activity_point_log (id, achievement_id, admin_user_id, suggested_points, assigned_points, is_overridden) " +
                     "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, UUID.randomUUID().toString());
            stmt.setString(2, log.getAchievementId());
            stmt.setString(3, log.getAdminUserId());
            stmt.setInt(4, log.getSuggestedPoints());
            stmt.setInt(5, log.getAssignedPoints());
            stmt.setBoolean(6, log.isOverridden());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public List<ActivityPointLog> getPointLogsByInstitution(String institution, int limit, int offset) {
        List<ActivityPointLog> list = new ArrayList<>();
        String sql = "SELECT apl.*, a.title AS achievement_title, " +
                     "admin_u.name AS admin_name, student_u.name AS student_name, " +
                     "c.name AS category_name, sg.group_name " +
                     "FROM activity_point_log apl " +
                     "INNER JOIN achievements a ON apl.achievement_id = a.id " +
                     "INNER JOIN users admin_u ON apl.admin_user_id = admin_u.id " +
                     "INNER JOIN users student_u ON a.user_id = student_u.id " +
                     "LEFT JOIN categories c ON a.category_id = c.id " +
                     "LEFT JOIN student_group_members sgm ON a.user_id = sgm.user_id " +
                     "LEFT JOIN student_groups sg ON sgm.group_id = sg.id " +
                     "WHERE student_u.institution = ? " +
                     "ORDER BY apl.logged_at DESC LIMIT ? OFFSET ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, institution);
            stmt.setInt(2, limit);
            stmt.setInt(3, offset);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapLogRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public int getPointLogCount(String institution) {
        String sql = "SELECT COUNT(*) FROM activity_point_log apl " +
                     "INNER JOIN achievements a ON apl.achievement_id = a.id " +
                     "INNER JOIN users u ON a.user_id = u.id " +
                     "WHERE u.institution = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, institution);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return 0;
    }

    // ===================== ROW MAPPERS =====================

    private ActivityPointRule mapRuleRow(ResultSet rs) throws SQLException {
        ActivityPointRule r = new ActivityPointRule();
        r.setId(rs.getString("id"));
        r.setGroupId(rs.getString("group_id"));
        r.setCategoryId(rs.getString("category_id"));
        r.setPointValue(rs.getInt("point_value"));
        
        int fp = rs.getInt("first_prize_points");
        if (!rs.wasNull()) r.setFirstPrizePoints(fp);
        
        int sp = rs.getInt("second_prize_points");
        if (!rs.wasNull()) r.setSecondPrizePoints(sp);
        
        int tp = rs.getInt("third_prize_points");
        if (!rs.wasNull()) r.setThirdPrizePoints(tp);

        r.setUpdatedBy(rs.getString("updated_by"));
        r.setUpdatedAt(rs.getTimestamp("updated_at"));
        try { r.setGroupName(rs.getString("group_name")); } catch (SQLException ignored) {}
        try { r.setCategoryName(rs.getString("category_name")); } catch (SQLException ignored) {}
        return r;
    }

    private ActivityPointLog mapLogRow(ResultSet rs) throws SQLException {
        ActivityPointLog l = new ActivityPointLog();
        l.setId(rs.getString("id"));
        l.setAchievementId(rs.getString("achievement_id"));
        l.setAdminUserId(rs.getString("admin_user_id"));
        l.setSuggestedPoints(rs.getInt("suggested_points"));
        l.setAssignedPoints(rs.getInt("assigned_points"));
        l.setOverridden(rs.getBoolean("is_overridden"));
        l.setLoggedAt(rs.getTimestamp("logged_at"));
        try { l.setAchievementTitle(rs.getString("achievement_title")); } catch (SQLException ignored) {}
        try { l.setAdminName(rs.getString("admin_name")); } catch (SQLException ignored) {}
        try { l.setStudentName(rs.getString("student_name")); } catch (SQLException ignored) {}
        try { l.setCategoryName(rs.getString("category_name")); } catch (SQLException ignored) {}
        try { l.setGroupName(rs.getString("group_name")); } catch (SQLException ignored) {}
        try { l.setDepartmentName(rs.getString("department_name")); } catch (SQLException ignored) {}
        return l;
    }

    // ===================== FILTERED AUDIT LOG (Academic Admin) =====================

    private String buildFilteredLogQuery(boolean isCount, String institution, String department,
            String groupId, String adminUserId, Boolean overriddenOnly, String dateFrom, String dateTo) {
        StringBuilder sb = new StringBuilder();
        if (isCount) {
            sb.append("SELECT COUNT(*) ");
        } else {
            sb.append("SELECT apl.*, a.title AS achievement_title, ");
            sb.append("admin_u.name AS admin_name, student_u.name AS student_name, ");
            sb.append("c.name AS category_name, sg.group_name, ");
            sb.append("COALESCE(d.name, student_u.department) AS department_name ");
        }
        sb.append("FROM activity_point_log apl ");
        sb.append("INNER JOIN achievements a ON apl.achievement_id = a.id ");
        sb.append("INNER JOIN users admin_u ON apl.admin_user_id = admin_u.id ");
        sb.append("INNER JOIN users student_u ON a.user_id = student_u.id ");
        sb.append("LEFT JOIN categories c ON a.category_id = c.id ");
        sb.append("LEFT JOIN student_group_members sgm ON a.user_id = sgm.user_id ");
        sb.append("LEFT JOIN student_groups sg ON sgm.group_id = sg.id ");
        sb.append("LEFT JOIN departments d ON student_u.department = CAST(d.id AS CHAR) ");
        sb.append("WHERE student_u.institution = ? ");

        if (department != null && !department.isEmpty()) {
            sb.append("AND (student_u.department = ? OR d.name = ? OR student_u.department = (SELECT name FROM departments WHERE CAST(id AS CHAR) = ? LIMIT 1)) ");
        }
        if (groupId != null && !groupId.isEmpty()) {
            sb.append("AND sg.id = ? ");
        }
        if (adminUserId != null && !adminUserId.isEmpty()) {
            sb.append("AND apl.admin_user_id = ? ");
        }
        if (overriddenOnly != null && overriddenOnly) {
            sb.append("AND apl.is_overridden = TRUE ");
        }
        if (dateFrom != null && !dateFrom.isEmpty()) {
            sb.append("AND apl.logged_at >= ? ");
        }
        if (dateTo != null && !dateTo.isEmpty()) {
            sb.append("AND apl.logged_at <= ? ");
        }

        if (!isCount) {
            sb.append("ORDER BY apl.logged_at DESC LIMIT ? OFFSET ?");
        }
        return sb.toString();
    }

    private int setFilteredParams(PreparedStatement stmt, int idx, String institution, String department,
            String groupId, String adminUserId, Boolean overriddenOnly, String dateFrom, String dateTo) throws SQLException {
        stmt.setString(idx++, institution);
        if (department != null && !department.isEmpty()) {
            stmt.setString(idx++, department);
            stmt.setString(idx++, department);
            stmt.setString(idx++, department);
        }
        if (groupId != null && !groupId.isEmpty()) {
            stmt.setString(idx++, groupId);
        }
        if (adminUserId != null && !adminUserId.isEmpty()) {
            stmt.setString(idx++, adminUserId);
        }
        if (dateFrom != null && !dateFrom.isEmpty()) {
            stmt.setString(idx++, dateFrom + " 00:00:00");
        }
        if (dateTo != null && !dateTo.isEmpty()) {
            stmt.setString(idx++, dateTo + " 23:59:59");
        }
        return idx;
    }

    public List<ActivityPointLog> getFilteredPointLogs(String institution, String department, String groupId,
            String adminUserId, Boolean overriddenOnly, String dateFrom, String dateTo, int limit, int offset) {
        List<ActivityPointLog> list = new ArrayList<>();
        String sql = buildFilteredLogQuery(false, institution, department, groupId, adminUserId, overriddenOnly, dateFrom, dateTo);
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            int idx = setFilteredParams(stmt, 1, institution, department, groupId, adminUserId, overriddenOnly, dateFrom, dateTo);
            stmt.setInt(idx++, limit);
            stmt.setInt(idx, offset);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapLogRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public int getFilteredPointLogCount(String institution, String department, String groupId,
            String adminUserId, Boolean overriddenOnly, String dateFrom, String dateTo) {
        String sql = buildFilteredLogQuery(true, institution, department, groupId, adminUserId, overriddenOnly, dateFrom, dateTo);
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            setFilteredParams(stmt, 1, institution, department, groupId, adminUserId, overriddenOnly, dateFrom, dateTo);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return 0;
    }
}
