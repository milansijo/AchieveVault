package com.jmsolutionss.utils;

import com.jmsolutionss.models.User;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Centralized authentication and authorization utility.
 * Replaces the repetitive session/role-check boilerplate across all servlets.
 */
public class AuthUtils {

    /**
     * Checks that the user is logged in. If not, redirects to the login page.
     *
     * @return the logged-in User object, or null if the user was redirected (caller must return).
     */
    public static User requireLogin(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/LoginServlet");
            return null;
        }
        return (User) session.getAttribute("user");
    }

    /**
     * Checks that the user is logged in AND has one of the specified roles.
     * If not logged in, redirects to login. If wrong role, redirects to dashboard.
     *
     * @param allowedRoles one or more role strings (e.g. "academic_admin", "super_admin")
     * @return the logged-in User object, or null if the user was redirected (caller must return).
     */
    public static User requireRole(HttpServletRequest request, HttpServletResponse response, String... allowedRoles) throws IOException {
        User user = requireLogin(request, response);
        if (user == null) {
            return null; // Already redirected to login
        }

        String userRole = user.getRole();
        for (String role : allowedRoles) {
            if (role.equals(userRole)) {
                return user;
            }
        }

        // User is logged in but has the wrong role
        response.sendRedirect(request.getContextPath() + "/dashboard");
        return null;
    }
}
