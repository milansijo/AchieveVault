package com.jmsolutionss.dao;

import com.jmsolutionss.models.Goal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class GoalDAO implements IGoalDAO {

    public boolean addGoal(Goal goal) {
        String sql = "INSERT INTO goals (id, user_id, name, target_milestone, current_progress, target_date, category_id) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            goal.setId(UUID.randomUUID().toString());
            stmt.setString(1, goal.getId());
            stmt.setString(2, goal.getUserId());
            stmt.setString(3, goal.getName());
            stmt.setString(4, goal.getTargetMilestone());
            stmt.setInt(5, goal.getCurrentProgress());
            stmt.setDate(6, goal.getTargetDate());
            stmt.setString(7, goal.getCategoryId());

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public List<Goal> getGoalsByUserId(String userId) {
        List<Goal> list = new ArrayList<>();
        String sql = "SELECT g.*, c.name as category_name, c.icon as category_icon FROM goals g LEFT JOIN categories c ON g.category_id = c.id WHERE g.user_id = ? ORDER BY g.target_date ASC";

        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, userId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                Goal g = new Goal();
                g.setId(rs.getString("id"));
                g.setUserId(rs.getString("user_id"));
                g.setName(rs.getString("name"));
                g.setTargetMilestone(rs.getString("target_milestone"));
                g.setCurrentProgress(rs.getInt("current_progress"));
                g.setTargetDate(rs.getDate("target_date"));
                g.setCategoryId(rs.getString("category_id"));
                g.setCompleted(rs.getBoolean("is_completed"));
                g.setCreatedAt(rs.getTimestamp("created_at"));

                if (g.getCategoryId() != null) {
                    com.jmsolutionss.models.Category c = new com.jmsolutionss.models.Category();
                    c.setId(g.getCategoryId());
                    c.setName(rs.getString("category_name"));
                    c.setIcon(rs.getString("category_icon"));
                    g.setCategory(c);
                }

                list.add(g);
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public Goal getGoalById(String id) {
        String sql = "SELECT g.*, c.name as category_name, c.icon as category_icon FROM goals g LEFT JOIN categories c ON g.category_id = c.id WHERE g.id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, id);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                Goal g = new Goal();
                g.setId(rs.getString("id"));
                g.setUserId(rs.getString("user_id"));
                g.setName(rs.getString("name"));
                g.setTargetMilestone(rs.getString("target_milestone"));
                g.setCurrentProgress(rs.getInt("current_progress"));
                g.setTargetDate(rs.getDate("target_date"));
                g.setCategoryId(rs.getString("category_id"));
                g.setCompleted(rs.getBoolean("is_completed"));
                g.setCreatedAt(rs.getTimestamp("created_at"));

                if (g.getCategoryId() != null) {
                    com.jmsolutionss.models.Category c = new com.jmsolutionss.models.Category();
                    c.setId(g.getCategoryId());
                    c.setName(rs.getString("category_name"));
                    c.setIcon(rs.getString("category_icon"));
                    g.setCategory(c);
                }
                return g;
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return null;
    }

    public boolean updateGoal(Goal goal) {
        String sql = "UPDATE goals SET name=?, target_milestone=?, current_progress=?, target_date=?, category_id=?, is_completed=? WHERE id=? AND user_id=?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, goal.getName());
            stmt.setString(2, goal.getTargetMilestone());
            stmt.setInt(3, goal.getCurrentProgress());
            stmt.setDate(4, goal.getTargetDate());
            stmt.setString(5, goal.getCategoryId());
            stmt.setBoolean(6, goal.isCompleted());
            stmt.setString(7, goal.getId());
            stmt.setString(8, goal.getUserId());

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public boolean deleteGoal(String id) {
        String sql = "DELETE FROM goals WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }
}
