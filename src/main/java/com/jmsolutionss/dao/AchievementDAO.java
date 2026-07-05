package com.jmsolutionss.dao;

import com.jmsolutionss.models.Achievement;
import com.jmsolutionss.models.Category;
import java.sql.*;
import java.util.*;

public class AchievementDAO implements IAchievementDAO {

    private static final String BASE_SELECT = "SELECT a.*, c.name as category_name, c.type as category_type, c.icon as category_icon FROM achievements a LEFT JOIN categories c ON a.category_id = c.id";

    private Achievement mapRow(ResultSet rs) throws SQLException {
        Achievement a = new Achievement();
        a.setId(rs.getString("id"));
        a.setUserId(rs.getString("user_id"));
        a.setTitle(rs.getString("title"));
        a.setType(rs.getString("type"));
        a.setCategoryId(rs.getString("category_id"));
        a.setDescription(rs.getString("description"));
        a.setStatus(rs.getString("status"));
        a.setActivityPoints(rs.getInt("activity_points"));
        a.setDate(rs.getDate("date"));
        a.setDocumentUrl(rs.getString("document_url"));
        a.setFileName(rs.getString("file_name"));
        a.setFileType(rs.getString("file_type"));
        a.setFileSize(rs.getLong("file_size"));
        a.setNotes(rs.getString("notes"));
        try { a.setPrizeRank(rs.getString("prize_rank")); } catch (Exception ignored) {}
        a.setHighlighted(rs.getBoolean("is_highlighted"));
        a.setCreatedAt(rs.getTimestamp("created_at"));

        if (a.getCategoryId() != null) {
            Category c = new Category();
            c.setId(a.getCategoryId());
            c.setName(rs.getString("category_name"));
            c.setIcon(rs.getString("category_icon"));
            try { c.setType(rs.getString("category_type")); } catch (Exception ignored) {}
            a.setCategory(c);
        }

        try {
            a.setUserName(rs.getString("user_name"));
            a.setUserEmail(rs.getString("user_email"));
            a.setUserDepartment(rs.getString("user_department"));
        } catch (Exception ignored) {}

        return a;
    }

    public boolean addAchievement(Achievement a) {
        String sql = "INSERT INTO achievements (id, user_id, title, type, category_id, description, status, activity_points, date, document_url, file_name, file_type, file_size, notes, prize_rank, is_highlighted) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            a.setId(UUID.randomUUID().toString());
            stmt.setString(1, a.getId());
            stmt.setString(2, a.getUserId());
            stmt.setString(3, a.getTitle());
            stmt.setString(4, a.getType());
            stmt.setString(5, a.getCategoryId());
            stmt.setString(6, a.getDescription());
            stmt.setString(7, a.getStatus() != null ? a.getStatus() : "pending");
            stmt.setInt(8, a.getActivityPoints());
            stmt.setDate(9, a.getDate());
            stmt.setString(10, a.getDocumentUrl());
            stmt.setString(11, a.getFileName());
            stmt.setString(12, a.getFileType());
            stmt.setLong(13, a.getFileSize());
            stmt.setString(14, a.getNotes());
            stmt.setString(15, a.getPrizeRank());
            stmt.setBoolean(16, a.isHighlighted());

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public List<Achievement> getAchievementsByUserId(String userId) {
        List<Achievement> list = new ArrayList<>();
        String sql = BASE_SELECT + " WHERE a.user_id = ? ORDER BY a.date DESC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, userId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public List<Achievement> getAchievementsByUserIdFiltered(String userId, String type, String status,
            String categoryId, String search) {
        List<Achievement> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(BASE_SELECT);
        sql.append(" WHERE a.user_id = ?");
        List<Object> params = new ArrayList<>();
        params.add(userId);

        if (type != null && !type.isEmpty()) {
            sql.append(" AND a.type = ?");
            params.add(type);
        }
        if (status != null && !status.isEmpty()) {
            sql.append(" AND a.status = ?");
            params.add(status);
        }
        if (categoryId != null && !categoryId.isEmpty()) {
            sql.append(" AND a.category_id = ?");
            params.add(categoryId);
        }
        if (search != null && !search.isEmpty()) {
            sql.append(" AND (a.title LIKE ? OR a.description LIKE ?)");
            params.add("%" + search + "%");
            params.add("%" + search + "%");
        }
        sql.append(" ORDER BY a.date DESC");

        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                stmt.setObject(i + 1, params.get(i));
            }
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public Achievement getAchievementById(String id) {
        String sql = BASE_SELECT + " WHERE a.id = ?";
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

    public boolean updateAchievement(Achievement a) {
        String sql = "UPDATE achievements SET title=?, type=?, category_id=?, description=?, status=?, activity_points=?, date=?, document_url=?, file_name=?, file_type=?, file_size=?, notes=?, prize_rank=?, is_highlighted=? WHERE id=? AND user_id=?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, a.getTitle());
            stmt.setString(2, a.getType());
            stmt.setString(3, a.getCategoryId());
            stmt.setString(4, a.getDescription());
            stmt.setString(5, a.getStatus() != null ? a.getStatus() : "pending");
            stmt.setInt(6, a.getActivityPoints());
            stmt.setDate(7, a.getDate());
            stmt.setString(8, a.getDocumentUrl());
            stmt.setString(9, a.getFileName());
            stmt.setString(10, a.getFileType());
            stmt.setLong(11, a.getFileSize());
            stmt.setString(12, a.getNotes());
            stmt.setString(13, a.getPrizeRank());
            stmt.setBoolean(14, a.isHighlighted());
            stmt.setString(15, a.getId());
            stmt.setString(16, a.getUserId());

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public boolean deleteAchievement(String id) {
        String sql = "DELETE FROM achievements WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public List<Achievement> getAchievementsByStatus(String status) {
        List<Achievement> list = new ArrayList<>();
        String sql = "SELECT a.*, c.name as category_name, c.type as category_type, c.icon as category_icon, u.name as user_name, u.email as user_email, COALESCE(d.name, u.department) as user_department " +
                     "FROM achievements a JOIN categories c ON a.category_id = c.id JOIN users u ON a.user_id = u.id LEFT JOIN departments d ON u.department = CAST(d.id AS CHAR) " +
                     "WHERE a.status = ? ORDER BY a.date DESC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, status);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public List<Achievement> getAchievementsByStatusAndInstitution(String status, String institution) {
        List<Achievement> list = new ArrayList<>();
        String sql = "SELECT a.*, c.name as category_name, c.type as category_type, c.icon as category_icon, u.name as user_name, u.email as user_email, COALESCE(d.name, u.department) as user_department " +
                     "FROM achievements a JOIN categories c ON a.category_id = c.id JOIN users u ON a.user_id = u.id LEFT JOIN departments d ON u.department = CAST(d.id AS CHAR) " +
                     "WHERE a.status = ? AND u.institution = ? ORDER BY a.date DESC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, status);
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

    public boolean updateAchievementStatus(String id, String status) {
        String sql = "UPDATE achievements SET status = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, status);
            stmt.setString(2, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public boolean updateAchievementStatusAndPoints(String id, String status, int points) {
        String sql = "UPDATE achievements SET status = ?, activity_points = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, status);
            stmt.setInt(2, points);
            stmt.setString(3, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public int getTotalActivityPointsByUserId(String userId) {
        String sql = "SELECT SUM(activity_points) as total FROM achievements WHERE user_id = ? AND status IN ('approved', 'verified')";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, userId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return rs.getInt("total");
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return 0;
    }

    // ========================
    // Aggregate Query Methods
    // ========================

    public Map<Integer, int[]> getMonthlyCountsByType(String userId, int year) {
        Map<Integer, int[]> result = new LinkedHashMap<>();
        // Initialize all 12 months
        for (int m = 1; m <= 12; m++) {
            result.put(m, new int[]{0, 0, 0}); // [academic, extracurricular, professional]
        }

        String sql = "SELECT MONTH(date) as m, type, COUNT(*) as cnt FROM achievements WHERE user_id = ? AND YEAR(date) = ? GROUP BY MONTH(date), type";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, userId);
            stmt.setInt(2, year);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                int month = rs.getInt("m");
                String type = rs.getString("type");
                int count = rs.getInt("cnt");
                int[] arr = result.get(month);
                if (arr != null && type != null) {
                    switch (type.toLowerCase()) {
                        case "academic": arr[0] = count; break;
                        case "extracurricular": arr[1] = count; break;
                        case "professional": arr[2] = count; break;
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return result;
    }

    public Map<String, Long> getCategoryCountsByUserId(String userId) {
        Map<String, Long> result = new LinkedHashMap<>();
        String sql = "SELECT c.name, COUNT(*) as cnt FROM achievements a JOIN categories c ON a.category_id = c.id WHERE a.user_id = ? GROUP BY c.name ORDER BY cnt DESC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, userId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                result.put(rs.getString("name"), rs.getLong("cnt"));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return result;
    }

    public Map<String, Long> getStatusCountsByUserId(String userId) {
        Map<String, Long> result = new LinkedHashMap<>();
        result.put("verified", 0L);
        result.put("pending", 0L);
        result.put("rejected", 0L);

        String sql = "SELECT status, COUNT(*) as cnt FROM achievements WHERE user_id = ? GROUP BY status";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, userId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                result.put(rs.getString("status"), rs.getLong("cnt"));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return result;
    }

    public int getCountForMonth(String userId, int year, int month) {
        String sql = "SELECT COUNT(*) as cnt FROM achievements WHERE user_id = ? AND YEAR(date) = ? AND MONTH(date) = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, userId);
            stmt.setInt(2, year);
            stmt.setInt(3, month);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return rs.getInt("cnt");
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return 0;
    }

    public List<Achievement> getAchievementsByUserIdAndCategory(String userId, String categoryId) {
        List<Achievement> list = new ArrayList<>();
        String sql = BASE_SELECT + " WHERE a.user_id = ? AND a.category_id = ? ORDER BY a.date DESC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, userId);
            stmt.setString(2, categoryId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    // ===================== INSTITUTION METRICS =====================

    /**
     * Returns per-institution achievement status counts.
     * Map key = institution name, value = int[3] where [0]=pending, [1]=forwarded, [2]=approved.
     */
    public java.util.Map<String, int[]> getAchievementCountsByInstitution() {
        java.util.Map<String, int[]> map = new java.util.LinkedHashMap<>();
        String sql = "SELECT u.institution, " +
                     "SUM(CASE WHEN a.status = 'pending' THEN 1 ELSE 0 END) AS pending_count, " +
                     "SUM(CASE WHEN a.status = 'forwarded' THEN 1 ELSE 0 END) AS forwarded_count, " +
                     "SUM(CASE WHEN a.status = 'approved' THEN 1 ELSE 0 END) AS approved_count " +
                     "FROM achievements a " +
                     "JOIN users u ON a.user_id = u.id " +
                     "WHERE u.institution IS NOT NULL AND u.institution != '' " +
                     "GROUP BY u.institution ORDER BY u.institution";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                int[] counts = new int[3];
                counts[0] = rs.getInt("pending_count");
                counts[1] = rs.getInt("forwarded_count");
                counts[2] = rs.getInt("approved_count");
                map.put(rs.getString("institution"), counts);
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return map;
    }
}
