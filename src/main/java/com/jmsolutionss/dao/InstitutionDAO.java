package com.jmsolutionss.dao;

import com.jmsolutionss.models.Institution;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class InstitutionDAO implements IInstitutionDAO {

    @Override
    public boolean createInstitution(Institution institution) {
        String sql = "INSERT INTO institutions (id, name) VALUES (?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            String id = UUID.randomUUID().toString();
            institution.setId(id);

            pstmt.setString(1, id);
            pstmt.setString(2, institution.getName());

            return pstmt.executeUpdate() > 0;

        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    @Override
    public List<Institution> getAllInstitutions() {
        List<Institution> institutions = new ArrayList<>();
        String sql = "SELECT * FROM institutions ORDER BY name ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {
                Institution inst = new Institution();
                inst.setId(rs.getString("id"));
                inst.setName(rs.getString("name"));
                inst.setCreatedAt(rs.getTimestamp("created_at"));
                institutions.add(inst);
            }

        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return institutions;
    }

    @Override
    public boolean deleteInstitution(String id) {
        String getNameSql = "SELECT name FROM institutions WHERE id = ?";
        String instName = null;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(getNameSql)) {
            pstmt.setString(1, id);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    instName = rs.getString("name");
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting institution name: " + e.getMessage());
            return false;
        }
        
        if (instName == null) return false;

        // We now delete ALL associated users, categories, courses, and groups to completely wipe the slate clean
        // This ensures that if the institution is recreated, old orphaned data doesn't automatically re-attach.
        String delUsers = "DELETE FROM users WHERE institution = ?";
        String delCategories = "DELETE FROM categories WHERE institution = ?";
        String delCourses = "DELETE FROM courses WHERE institution = ?";
        String delGroups = "DELETE FROM student_groups WHERE institution = ?";
        
        String delDeptSql = "DELETE FROM departments WHERE institution_id = ?";
        String sql = "DELETE FROM institutions WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (
                 PreparedStatement pstmtUsers = conn.prepareStatement(delUsers);
                 PreparedStatement pstmtCats = conn.prepareStatement(delCategories);
                 PreparedStatement pstmtCourses = conn.prepareStatement(delCourses);
                 PreparedStatement pstmtGroups = conn.prepareStatement(delGroups);
                 PreparedStatement pstmtDept = conn.prepareStatement(delDeptSql);
                 PreparedStatement pstmt = conn.prepareStatement(sql)) {
                 
                pstmtUsers.setString(1, instName);
                pstmtUsers.executeUpdate();

                pstmtCats.setString(1, instName);
                pstmtCats.executeUpdate();

                pstmtCourses.setString(1, instName);
                pstmtCourses.executeUpdate();

                pstmtGroups.setString(1, instName);
                pstmtGroups.executeUpdate();
                 
                pstmtDept.setString(1, id);
                pstmtDept.executeUpdate();
                
                pstmt.setString(1, id);
                int rows = pstmt.executeUpdate();
                
                conn.commit();
                return rows > 0;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException e) {
            System.err.println("Error deleting institution: " + e.getMessage());
            return false;
        }
    }
}
