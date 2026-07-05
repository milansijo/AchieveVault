package com.jmsolutionss.dao;

import com.jmsolutionss.models.PasswordResetToken;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class PasswordResetDAO implements IPasswordResetDAO {

    @Override
    public boolean saveToken(PasswordResetToken token) {
        String sql = "INSERT INTO password_resets (token, user_id, expiry_timestamp, is_used) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, token.getToken());
            stmt.setString(2, token.getUserId());
            stmt.setTimestamp(3, token.getExpiryTimestamp());
            stmt.setBoolean(4, token.isUsed());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    @Override
    public PasswordResetToken getToken(String token) {
        String sql = "SELECT * FROM password_resets WHERE token = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, token);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return new PasswordResetToken(
                        rs.getString("token"),
                        rs.getString("user_id"),
                        rs.getTimestamp("expiry_timestamp"),
                        rs.getBoolean("is_used")
                    );
                }
            }
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
        }
        return null;
    }

    @Override
    public boolean markTokenAsUsed(String token) {
        String sql = "UPDATE password_resets SET is_used = TRUE WHERE token = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, token);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }

    @Override
    public boolean deleteToken(String token) {
        String sql = "DELETE FROM password_resets WHERE token = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, token);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }
}
