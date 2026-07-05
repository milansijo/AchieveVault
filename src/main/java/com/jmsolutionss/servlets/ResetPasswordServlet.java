package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.IUserDAO;
import com.jmsolutionss.dao.UserDAO;
import com.jmsolutionss.dao.IPasswordResetDAO;
import com.jmsolutionss.dao.PasswordResetDAO;
import com.jmsolutionss.models.PasswordResetToken;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Timestamp;

@WebServlet("/reset-password")
public class ResetPasswordServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IUserDAO userDAO;
    private transient IPasswordResetDAO resetDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
        resetDAO = new PasswordResetDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String token = request.getParameter("token");
        if (token == null || token.trim().isEmpty()) {
            request.setAttribute("error", "Invalid or missing token.");
            request.getRequestDispatcher("/reset_password.jsp").forward(request, response);
            return;
        }

        PasswordResetToken resetToken = resetDAO.getToken(token);
        if (resetToken == null || resetToken.isUsed() || resetToken.getExpiryTimestamp().before(new Timestamp(System.currentTimeMillis()))) {
            request.setAttribute("error", "This reset link is invalid or has expired.");
        } else {
            request.setAttribute("token", token);
        }
        request.getRequestDispatcher("/reset_password.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String token = request.getParameter("token");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirm_password");

        if (token == null || token.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // Validate token again
        PasswordResetToken resetToken = resetDAO.getToken(token);
        if (resetToken == null || resetToken.isUsed() || resetToken.getExpiryTimestamp().before(new Timestamp(System.currentTimeMillis()))) {
            request.setAttribute("error", "This reset link is invalid or has expired.");
            request.getRequestDispatcher("/reset_password.jsp").forward(request, response);
            return;
        }

        // Validate password rules backend
        if (password == null || !com.jmsolutionss.utils.PasswordUtils.isValidPassword(password) || !password.equals(confirmPassword)) {
            request.setAttribute("error", "Password must be at least 8 characters long, contain upper/lower case, a digit, and a special character, or passwords do not match.");
            request.setAttribute("token", token);
            request.getRequestDispatcher("/reset_password.jsp").forward(request, response);
            return;
        }

        // Update password
        boolean updated = userDAO.resetPassword(resetToken.getUserId(), password);
        if (updated) {
            resetDAO.markTokenAsUsed(token); // Mark as used
            response.sendRedirect(request.getContextPath() + "/login.jsp?reset=success");
        } else {
            request.setAttribute("error", "An error occurred while resetting your password. Please try again.");
            request.setAttribute("token", token);
            request.getRequestDispatcher("/reset_password.jsp").forward(request, response);
        }
    }
}
