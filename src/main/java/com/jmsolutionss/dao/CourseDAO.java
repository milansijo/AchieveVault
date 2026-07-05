package com.jmsolutionss.dao;

import com.jmsolutionss.models.Course;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class CourseDAO implements ICourseDAO {

    @Override
    public boolean createCourse(Course course) {
        String sql = "INSERT INTO courses (id, institution, department, name, description, created_by) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            String id = UUID.randomUUID().toString();
            course.setId(id);
            
            pstmt.setString(1, id);
            pstmt.setString(2, course.getInstitution());
            pstmt.setString(3, course.getDepartment());
            pstmt.setString(4, course.getName());
            pstmt.setString(5, course.getDescription());
            pstmt.setString(6, course.getCreatedBy());
            
            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
            
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    @Override
    public Course getCourseById(String id) {
        String sql = "SELECT * FROM courses WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, id);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                return mapResultSetToCourse(rs);
            }
            
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return null;
    }

    @Override
    public List<Course> getCoursesByInstitution(String institution) {
        List<Course> courses = new ArrayList<>();
        String sql = "SELECT * FROM courses WHERE institution = ? ORDER BY name ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, institution);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                courses.add(mapResultSetToCourse(rs));
            }
            
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return courses;
    }

    @Override
    public List<Course> getCoursesByInstitutionAndDepartment(String institution, String department) {
        List<Course> courses = new ArrayList<>();
        if (institution == null || department == null) return courses;
        
        String sql = "SELECT * FROM courses WHERE institution = ? AND department = ? ORDER BY name ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, institution);
            pstmt.setString(2, department);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                courses.add(mapResultSetToCourse(rs));
            }
            
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return courses;
    }

    @Override
    public List<Course> getAllCourses() {
        List<Course> courses = new ArrayList<>();
        String sql = "SELECT * FROM courses ORDER BY name ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                courses.add(mapResultSetToCourse(rs));
            }
            
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return courses;
    }

    @Override
    public boolean deleteCourse(String id) {
        String sql = "DELETE FROM courses WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, id);
            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
            
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    @Override
    public boolean updateCourse(Course course) {
        String sql = "UPDATE courses SET department = ?, name = ?, description = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, course.getDepartment());
            pstmt.setString(2, course.getName());
            pstmt.setString(3, course.getDescription());
            pstmt.setString(4, course.getId());

            return pstmt.executeUpdate() > 0;

        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    @Override
    public boolean checkCourseExists(String institution, String department, String name) {
        String sql = "SELECT COUNT(*) FROM courses WHERE institution = ? AND department = ? AND name = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, institution);
            pstmt.setString(2, department);
            pstmt.setString(3, name);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            System.err.println("Error checking course existence: " + e.getMessage());
        }
        return false;
    }

    private Course mapResultSetToCourse(ResultSet rs) throws SQLException {
        Course course = new Course();
        course.setId(rs.getString("id"));
        course.setInstitution(rs.getString("institution"));
        course.setDepartment(rs.getString("department"));
        course.setName(rs.getString("name"));
        course.setDescription(rs.getString("description"));
        course.setCreatedBy(rs.getString("created_by"));
        course.setCreatedAt(rs.getTimestamp("created_at"));
        return course;
    }
}
