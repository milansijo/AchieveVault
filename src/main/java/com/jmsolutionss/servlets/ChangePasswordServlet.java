package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.IUserDAO;
import com.jmsolutionss.dao.UserDAO;
import com.jmsolutionss.models.User;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/change-password")
public class ChangePasswordServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IUserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Session guard — any authenticated user can change their password
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/LoginServlet");
            return;
        }

        User sessionUser = (User) session.getAttribute("user");

        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmNewPassword = request.getParameter("confirmNewPassword");

        // Validate: new passwords must match
        if (newPassword == null || !newPassword.equals(confirmNewPassword)) {
            response.sendRedirect(request.getContextPath() + "/profile?pwd_error=mismatch");
            return;
        }

        // Validate: new password minimum length and complexity
        if (!com.jmsolutionss.utils.PasswordUtils.isValidPassword(newPassword)) {
            response.sendRedirect(request.getContextPath() + "/profile?pwd_error=weak");
            return;
        }

        // Verify current password by attempting login
        User verified = userDAO.loginUser(sessionUser.getEmail(), currentPassword);
        if (verified == null) {
            response.sendRedirect(request.getContextPath() + "/profile?pwd_error=invalid");
            return;
        }

        // Update password
        boolean success = userDAO.resetPassword(sessionUser.getId(), newPassword);

        if (success) {
            response.sendRedirect(request.getContextPath() + "/profile?pwd_success=1");
        } else {
            response.sendRedirect(request.getContextPath() + "/profile?pwd_error=failed");
        }
    }
}
