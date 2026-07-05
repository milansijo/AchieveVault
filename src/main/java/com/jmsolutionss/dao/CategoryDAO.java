package com.jmsolutionss.dao;

import com.jmsolutionss.models.Category;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CategoryDAO implements ICategoryDAO {

    public List<Category> getAllCategories() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM categories";

        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                Category c = new Category();
                c.setId(rs.getString("id"));
                c.setName(rs.getString("name"));
                c.setType(rs.getString("type"));
                c.setIcon(rs.getString("icon"));
                c.setInstitution(rs.getString("institution"));
                list.add(c);
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    public List<Category> getCategoriesByInstitution(String institution) {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM categories WHERE institution = ? OR institution IS NULL OR institution = '' ORDER BY name ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, institution);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                Category c = new Category();
                c.setId(rs.getString("id"));
                c.setName(rs.getString("name"));
                c.setType(rs.getString("type"));
                c.setIcon(rs.getString("icon"));
                c.setInstitution(rs.getString("institution"));
                list.add(c);
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return list;
    }

    // Alias for backwards compatibility
    public List<Category> getCategoriesForInstitution(String institution) {
        return getCategoriesByInstitution(institution);
    }

    public Category getCategoryById(String id) {
        String sql = "SELECT * FROM categories WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, id);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                Category c = new Category();
                c.setId(rs.getString("id"));
                c.setName(rs.getString("name"));
                c.setType(rs.getString("type"));
                c.setIcon(rs.getString("icon"));
                c.setInstitution(rs.getString("institution"));
                return c;
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return null;
    }

    public boolean addCategory(Category c) {
        String sql = "INSERT INTO categories (id, name, type, icon, institution) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            c.setId(java.util.UUID.randomUUID().toString());
            stmt.setString(1, c.getId());
            stmt.setString(2, c.getName());
            stmt.setString(3, c.getType());
            stmt.setString(4, c.getIcon() != null ? c.getIcon() : "bi-tag");
            stmt.setString(5, c.getInstitution());

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public boolean updateCategory(Category c) {
        // institution guard in WHERE clause prevents cross-institution updates but allows legacy global categories
        String sql = "UPDATE categories SET name=?, type=?, icon=? WHERE id=? AND (institution=? OR institution IS NULL OR institution = '')";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, c.getName());
            stmt.setString(2, c.getType());
            stmt.setString(3, c.getIcon() != null ? c.getIcon() : "bi-tag");
            stmt.setString(4, c.getId());
            stmt.setString(5, c.getInstitution());

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    public boolean deleteCategory(String id) {
        return deleteCategory(id, null);
    }

    public boolean deleteCategory(String id, String institution) {
        String sql;
        if (institution != null) {
            sql = "DELETE FROM categories WHERE id = ? AND (institution = ? OR institution IS NULL OR institution = '')";
        } else {
            sql = "DELETE FROM categories WHERE id = ?";
        }
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, id);
            if (institution != null) {
                stmt.setString(2, institution);
            }
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }
}
