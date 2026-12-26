package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.AchievementDAO;
import com.jmsolutionss.dao.IAchievementDAO;
import com.jmsolutionss.models.Achievement;
import com.jmsolutionss.models.User;
import com.jmsolutionss.dao.UserDAO;
import com.jmsolutionss.dao.IUserDAO;

import java.io.*;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Serves certificate files from persistent storage.
 * Accessible to: file owner (student), teachers, academic_admins.
 * URL: /files/certificate?id={achievementId}
 */
@WebServlet({"/files/certificate", "/files/certificate/*"})
public class FileServingServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static final String PERSISTENT_UPLOAD_DIR = System.getProperty("catalina.base") + File.separator + "achievement-uploads";
    private transient IAchievementDAO achievementDAO;
    private transient IUserDAO userDAO;

    public void init() {
        achievementDAO = new AchievementDAO();
        userDAO = new UserDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Login required");
            return;
        }

        User user = (User) session.getAttribute("user");
        String achievementId = request.getParameter("id");
        
        if (achievementId == null || achievementId.isEmpty()) {
            String pathInfo = request.getPathInfo();
            if (pathInfo != null && pathInfo.length() > 1) {
                String[] parts = pathInfo.substring(1).split("/");
                if (parts.length > 0) {
                    achievementId = parts[0];
                }
            }
        }

        if (achievementId == null || achievementId.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing achievement ID");
            return;
        }

        Achievement a = achievementDAO.getAchievementById(achievementId);
        if (a == null || !a.hasFile()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "File not found");
            return;
        }

        // Access control: owner, teacher, or academic_admin can view
        String role = user.getRole();
        boolean isOwner = a.getUserId().equals(user.getId());
        boolean isAdmin = "teacher".equals(role) || "academic_admin".equals(role);

        if (!isOwner && !isAdmin) {
            response.sendRedirect(request.getContextPath() + "/dashboard?error=access_denied");
            return;
        }

        if (isAdmin && !isOwner) {
            User owner = userDAO.getUserById(a.getUserId());
            if (owner == null || !user.getInstitution().equals(owner.getInstitution())) {
                response.sendRedirect(request.getContextPath() + "/dashboard?error=access_denied_institution");
                return;
            }
        }

        // Try persistent location first, fall back to webapp path
        Path persistentDir = Paths.get(PERSISTENT_UPLOAD_DIR).normalize();
        Path filePath = persistentDir.resolve(a.getDocumentUrl()).normalize();

        if (!filePath.startsWith(persistentDir)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied");
            return;
        }

        if (!Files.exists(filePath)) {
            // Fallback: try old webapp-relative path
            String appPath = request.getServletContext().getRealPath("");
            if (appPath != null) {
                Path appDirPath = Paths.get(appPath).normalize();
                filePath = appDirPath.resolve(a.getDocumentUrl()).normalize();
                if (!filePath.startsWith(appDirPath)) {
                    response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied");
                    return;
                }
            }
        }

        if (!Files.exists(filePath)) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "File not found on server");
            return;
        }

        // Check if this is a view or download request
        String mode = request.getParameter("mode");
        String contentType = a.getFileType() != null ? a.getFileType() : "application/octet-stream";
        response.setContentType(contentType);
        // Do NOT set Content-Length here: the stored fileSize is the original unencrypted size,
        // but the file on disk is encrypted (with AES-GCM IV + tag overhead). Since we stream-
        // decrypt on the fly, the server will use chunked transfer encoding automatically.
        response.setHeader("Accept-Ranges", "none");
        response.setHeader("X-Content-Type-Options", "nosniff");

        if ("view".equals(mode)) {
            response.setHeader("Content-Disposition", "inline; filename=\"" + a.getFileName() + "\"");
        } else {
            response.setHeader("Content-Disposition", "attachment; filename=\"" + a.getFileName() + "\"");
        }

        try (InputStream in = Files.newInputStream(filePath);
             OutputStream out = response.getOutputStream()) {
            com.jmsolutionss.utils.FileEncryptionUtil.decryptStream(in, out);
        } catch (Exception e) {
            throw new IOException("Failed to decrypt file", e);
        }
    }
}
