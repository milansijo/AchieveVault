package com.jmsolutionss.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    private static final String URL;
    private static final String USER;
    private static final String PASSWORD;

    static {
        // Load JDBC driver once at class initialization, not on every getConnection() call
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("MySQL JDBC Driver not found on classpath", e);
        }

        String dbUrl = System.getenv("DB_URL");
        String dbUser = System.getenv("DB_USER");
        String dbPassword = System.getenv("DB_PASSWORD");
        
        if (dbUrl == null || dbUrl.trim().isEmpty()) {
            URL = "jdbc:mysql://localhost:3306/jm_achievement_tracker?useSSL=true&serverTimezone=UTC&allowPublicKeyRetrieval=true";
        } else {
            URL = dbUrl;
        }

        if (dbUser == null || dbUser.trim().isEmpty()) {
            throw new IllegalStateException(
                "FATAL: DB_USER environment variable is not set. " +
                "Set it in Tomcat's setenv.bat (local) or AWS Environment Properties (production)."
            );
        }
        if (dbPassword == null) {
            throw new IllegalStateException(
                "FATAL: DB_PASSWORD environment variable is not set. " +
                "Set it in Tomcat's setenv.bat (local) or AWS Environment Properties (production)."
            );
        }
        USER = dbUser;
        PASSWORD = dbPassword;
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
