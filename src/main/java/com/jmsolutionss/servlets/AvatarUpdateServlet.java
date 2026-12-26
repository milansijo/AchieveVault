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

@WebServlet("/avatar/update")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 5 * 1024 * 1024,
    maxRequestSize = 6 * 1024 * 1024
)
public class AvatarUpdateServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IUserDAO userDAO;
    private static final String PERSISTENT_AVATAR_DIR = System.getProperty("catalina.base") + File.separator + "achievement-uploads" + File.separator + "avatars";

    public void init() {
        userDAO = new UserDAO();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.print("{\"error\": \"Unauthorized\"}");
            return;
        }

        // Defence in depth: CsrfFilter also validates this token for multipart/form-data requests
        String sessionToken = (String) session.getAttribute("csrfToken");
        String requestToken = request.getParameter("csrf_token");
        if (sessionToken == null || !sessionToken.equals(requestToken)) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            out.print("{\"error\": \"Invalid or missing CSRF token\"}");
            return;
        }

        User sessionUser = (User) session.getAttribute("user");
        String userId = sessionUser.getId();
        User user = userDAO.getUserById(userId);

        if (user == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.print("{\"error\": \"User not found\"}");
            return;
        }

        String action = request.getParameter("action");

        if ("remove".equals(action)) {
            if (user.getAvatar() != null && !user.getAvatar().isEmpty()) {
                deletePhysicalFile(user.getAvatar());
                user.setAvatar(null);
                userDAO.updateUser(user);
                session.setAttribute("user", user);
            }
            out.print("{\"success\": true, \"avatarUrl\": null}");
            return;
        }

        Part avatarPart = request.getPart("avatarFile");
        if (avatarPart != null && avatarPart.getSize() > 0) {
            String contentType = avatarPart.getContentType();
            if (contentType == null || (!contentType.equals("image/png") && !contentType.equals("image/jpeg") && !contentType.equals("image/gif"))) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.print("{\"error\": \"Invalid file type. Only PNG, JPEG, and GIF are allowed.\"}");
                return;
            }

            // Delete old
            if (user.getAvatar() != null && !user.getAvatar().isEmpty()) {
                deletePhysicalFile(user.getAvatar());
            }

            Path uploadPath = Paths.get(PERSISTENT_AVATAR_DIR, userId);
            if (!Files.exists(uploadPath)) {
                Files.createDirectories(uploadPath);
            }

            String uniqueName = "avatar_" + UUID.randomUUID().toString().substring(0, 8) + ".png"; // Always cropped as png
            Path filePath = uploadPath.resolve(uniqueName);

            try (InputStream input = avatarPart.getInputStream();
                 OutputStream fileOutput = Files.newOutputStream(filePath)) {
                byte[] buffer = new byte[4096];
                int bytesRead;
                while ((bytesRead = input.read(buffer)) != -1) {
                    fileOutput.write(buffer, 0, bytesRead);
                }
            }

            String relativePath = userId + "/" + uniqueName;
            user.setAvatar(relativePath);
            userDAO.updateUser(user);
            session.setAttribute("user", user);

            out.print("{\"success\": true, \"avatarUrl\": \"" + request.getContextPath() + "/avatar/" + relativePath + "\"}");
            return;
        }

        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        out.print("{\"error\": \"No file provided\"}");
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
}
