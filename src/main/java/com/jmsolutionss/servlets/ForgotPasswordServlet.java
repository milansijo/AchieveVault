package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.IUserDAO;
import com.jmsolutionss.dao.UserDAO;
import com.jmsolutionss.dao.IPasswordResetDAO;
import com.jmsolutionss.dao.PasswordResetDAO;
import com.jmsolutionss.models.User;
import com.jmsolutionss.models.PasswordResetToken;
import com.jmsolutionss.utils.EmailService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Timestamp;
import java.util.UUID;

@WebServlet("/forgot-password")
public class ForgotPasswordServlet extends HttpServlet {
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
        request.getRequestDispatcher("/forgot_password.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String email = request.getParameter("email");
        if (email != null && !email.trim().isEmpty()) {
            User user = userDAO.getUserByEmail(email.trim());
            if (user != null) {
                String token = UUID.randomUUID().toString() + "-" + UUID.randomUUID().toString();
                Timestamp expiry = new Timestamp(System.currentTimeMillis() + (30 * 60 * 1000)); // 30 minutes
                PasswordResetToken resetToken = new PasswordResetToken(token, user.getId(), expiry, false);
                
                if (resetDAO.saveToken(resetToken)) {
                    String resetLink = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort() 
                            + request.getContextPath() + "/reset-password?token=" + token;
                    try {
                        EmailService.sendPasswordResetEmail(getServletContext(), email, resetLink);
                    } catch (Exception e) {
                        System.err.println("Error: " + e.getMessage());
                        // Even if email fails, we don't tell the user.
                    }
                }
            }
        }
        
        request.setAttribute("message", "If this email is registered you will receive a reset link shortly.");
        request.getRequestDispatcher("/forgot_password.jsp").forward(request, response);
    }
}
