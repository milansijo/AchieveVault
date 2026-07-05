package com.jmsolutionss.servlets;

import java.io.*;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/avatar/*")
public class AvatarServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static final String PERSISTENT_AVATAR_DIR = System.getProperty("catalina.base") + File.separator + "achievement-uploads" + File.separator + "avatars";

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // URL pattern: /avatar/userId/filename.ext
        String pathInfo = request.getPathInfo();
        if (pathInfo == null || pathInfo.equals("/")) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        // Remove leading slash
        String relativePath = pathInfo.substring(1);
        Path filePath = Paths.get(PERSISTENT_AVATAR_DIR, relativePath);

        // Security: prevent path traversal
        if (!filePath.normalize().startsWith(Paths.get(PERSISTENT_AVATAR_DIR).normalize())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        if (!Files.exists(filePath)) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        // Determine content type
        String contentType = Files.probeContentType(filePath);
        if (contentType == null) {
            contentType = "application/octet-stream";
        }

        response.setContentType(contentType);
        response.setContentLengthLong(Files.size(filePath));

        // Cache for 1 hour
        response.setHeader("Cache-Control", "public, max-age=3600");

        try (InputStream in = Files.newInputStream(filePath);
             OutputStream out = response.getOutputStream()) {
            byte[] buffer = new byte[4096];
            int bytesRead;
            while ((bytesRead = in.read(buffer)) != -1) {
                out.write(buffer, 0, bytesRead);
            }
        }
    }
}
