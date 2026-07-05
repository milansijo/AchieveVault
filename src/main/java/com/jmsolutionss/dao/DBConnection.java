package com.jmsolutionss.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    private static final String URL;
    private static final String USER;
    private static final String PASSWORD;

    static {
        String dbUrl = System.getenv("DB_URL");
        String dbUser = System.getenv("DB_USER");
        String dbPassword = System.getenv("DB_PASSWORD");
        
        if (dbUrl == null || dbUrl.trim().isEmpty()) {
            URL = "jdbc:mysql://localhost:3306/jm_achievement_tracker?useSSL=true&serverTimezone=UTC&allowPublicKeyRetrieval=true";
        } else {
            URL = dbUrl;
        }

        if (dbUser == null || dbUser.trim().isEmpty() || dbPassword == null || dbPassword.trim().isEmpty()) {
            System.err.println("WARNING: DB_USER and DB_PASSWORD environment variables are missing. Falling back to default root credentials for local development.");
            USER = "root";
            PASSWORD = "root";
        } else {
            USER = dbUser;
            PASSWORD = dbPassword;
        }
    }

    public static Connection getConnection() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL JDBC Driver not found", e);
        }
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
