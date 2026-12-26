package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.IUserDAO;
import com.jmsolutionss.dao.UserDAO;
import com.jmsolutionss.models.User;

import java.io.*;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.UUID;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

@WebServlet("/profile")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,     // 1 MB
    maxFileSize = 5 * 1024 * 1024,        // 5 MB
    maxRequestSize = 6 * 1024 * 1024      // 6 MB
)
public class ProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IUserDAO userDAO;
    private static final String PERSISTENT_AVATAR_DIR = System.getProperty("catalina.base") + File.separator + "achievement-uploads" + File.separator + "avatars";
    private static final String[] ALLOWED_IMAGE_EXTENSIONS = {
        ".jpg", ".jpeg", ".png", ".gif", ".webp"
    };

    public void init() {
        userDAO = new UserDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        User sessionUser = (User) session.getAttribute("user");
        // Fetch fresh data from DB
        User user = userDAO.getUserById(sessionUser.getId());
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        request.setAttribute("profileUser", user);
        request.getRequestDispatcher("/account.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // Defence in depth: CsrfFilter also validates this token for multipart/form-data requests
        String sessionToken = (String) session.getAttribute("csrfToken");
        String requestToken = request.getParameter("csrf_token");
        if (sessionToken == null || !sessionToken.equals(requestToken)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid or missing CSRF token");
            return;
        }

        User sessionUser = (User) session.getAttribute("user");
        String userId = sessionUser.getId();

        if ("super_admin".equals(sessionUser.getRole())) {
            String newName = request.getParameter("name");
            String newEmail = request.getParameter("email");
            
            if (newName != null && !newName.trim().isEmpty() && newEmail != null && !newEmail.trim().isEmpty()) {
                User dbUser = userDAO.getUserById(userId);
                if (dbUser != null) {
                    dbUser.setName(newName.trim());
                    dbUser.setEmail(newEmail.trim());
                    boolean success = userDAO.updateUser(dbUser);
                    
                    if (success) {
                        // Update session user name too
                        sessionUser.setName(dbUser.getName());
                        sessionUser.setEmail(dbUser.getEmail());
                        session.setAttribute("user", sessionUser);
                        response.sendRedirect("profile?success=1");
                        return;
                    }
                }
            }
            response.sendRedirect("profile?error=1");
            return;
        }

        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "Profile updates are no longer accepted via this endpoint for non-superadmins.");
    }

    private void deletePhysicalFile(String relativePath) {
        if (relativePath == null || relativePath.isEmpty()) return;
        try {
            Path path = Paths.get(PERSISTENT_AVATAR_DIR, relativePath);
            Files.deleteIfExists(path);
        } catch (Exception e) {
            System.err.println("Error: " + e.getMessage());
        }
    }

    private String getFileName(Part part) {
        String contentDisp = part.getHeader("content-disposition");
        if (contentDisp != null) {
            for (String token : contentDisp.split(";")) {
                if (token.trim().startsWith("filename")) {
                    String name = token.substring(token.indexOf('=') + 1).trim().replace("\"", "");
                    int idx = name.lastIndexOf(File.separator);
                    if (idx >= 0) name = name.substring(idx + 1);
                    idx = name.lastIndexOf('/');
                    if (idx >= 0) name = name.substring(idx + 1);
                    return name;
                }
            }
        }
        return null;
    }

    private String getExtension(String filename) {
        int dot = filename.lastIndexOf('.');
        return dot >= 0 ? filename.substring(dot) : "";
    }
}
