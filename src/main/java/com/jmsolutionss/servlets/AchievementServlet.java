package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.AchievementDAO;
import com.jmsolutionss.dao.CategoryDAO;
import com.jmsolutionss.dao.IAchievementDAO;
import com.jmsolutionss.dao.ICategoryDAO;
import com.jmsolutionss.models.Achievement;
import com.jmsolutionss.models.Category;
import com.jmsolutionss.models.User;

import java.io.*;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.Date;
import java.util.List;
import java.util.UUID;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

@WebServlet("/achievements")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,     // 1 MB
    maxFileSize = 10 * 1024 * 1024,       // 10 MB
    maxRequestSize = 11 * 1024 * 1024     // 11 MB
)
public class AchievementServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IAchievementDAO achievementDAO;
    private transient ICategoryDAO categoryDAO;

    private static final String UPLOAD_DIR = "uploads";
    private static final String PERSISTENT_UPLOAD_DIR = System.getProperty("catalina.base") + File.separator + "achievement-uploads";
    private static final String[] ALLOWED_EXTENSIONS = {
        ".pdf", ".jpg", ".jpeg", ".png", ".gif", ".doc", ".docx"
    };

    public void init() {
        achievementDAO = new AchievementDAO();
        categoryDAO = new CategoryDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");
        String action = request.getParameter("action");

        if (action == null) {
            action = "list";
        }

        // Teachers and academic admins cannot access the achievements page at all
        boolean isTeacher = "teacher".equals(user.getRole());
        boolean isAcademicAdmin = "academic_admin".equals(user.getRole());
        if (isTeacher || isAcademicAdmin) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        try {
            switch (action) {
                case "add":
                    showAddForm(request, response, user);
                    break;
                case "edit":
                    showEditForm(request, response, user);
                    break;
                case "download":
                    downloadFile(request, response, user.getId());
                    break;
                default:
                    listAchievements(request, response, user.getId());
                    break;
            }
        } catch (Exception ex) {
            throw new ServletException(ex);
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");

        // Only students can insert, update, or delete their achievements
        String role = user.getRole();
        if ("teacher".equals(role) || "academic_admin".equals(role) || "super_admin".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        // Defence in depth: CsrfFilter also validates this token for multipart/form-data requests
        String sessionToken = (String) session.getAttribute("csrfToken");
        String requestToken = request.getParameter("csrf_token");
        if (sessionToken == null || !sessionToken.equals(requestToken)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid or missing CSRF token");
            return;
        }

        String action = request.getParameter("action");

        if ("insert".equals(action)) {
            insertAchievement(request, response, user.getId());
        } else if ("update".equals(action)) {
            updateAchievement(request, response, user.getId());
        } else if ("delete".equals(action)) {
            deleteAchievement(request, response, user.getId());
        } else {
            response.sendRedirect("achievements");
        }
    }

    private void listAchievements(HttpServletRequest request, HttpServletResponse response, String userId)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (User) session.getAttribute("user");
        // Get filter params
        String type = request.getParameter("type");
        String status = request.getParameter("status");
        String categoryId = request.getParameter("categoryId");
        String search = request.getParameter("search");

        boolean hasFilters = (type != null && !type.isEmpty()) ||
                             (status != null && !status.isEmpty()) ||
                             (categoryId != null && !categoryId.isEmpty()) ||
                             (search != null && !search.isEmpty());

        List<Achievement> list;
        if (hasFilters) {
            list = achievementDAO.getAchievementsByUserIdFiltered(userId, type, status, categoryId, search);
        } else {
            list = achievementDAO.getAchievementsByUserId(userId);
        }

        // Pass categories for filter dropdown
        List<Category> categories = categoryDAO.getCategoriesForInstitution(user.getInstitution());

        request.setAttribute("achievements", list);
        request.setAttribute("categories", categories);
        request.setAttribute("filterType", type);
        request.setAttribute("filterStatus", status);
        request.setAttribute("filterCategoryId", categoryId);
        request.setAttribute("filterSearch", search);
        request.getRequestDispatcher("/achievements.jsp").forward(request, response);
    }

    private void showAddForm(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        List<Category> categories = categoryDAO.getCategoriesForInstitution(user.getInstitution());
        request.setAttribute("categories", categories);
        request.getRequestDispatcher("/add_achievement.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        String id = request.getParameter("id");
        Achievement existingAchievement = achievementDAO.getAchievementById(id);

        if (existingAchievement != null && existingAchievement.getUserId().equals(user.getId())) {
            List<Category> categories = categoryDAO.getCategoriesForInstitution(user.getInstitution());
            request.setAttribute("achievement", existingAchievement);
            request.setAttribute("categories", categories);
            request.getRequestDispatcher("/edit_achievement.jsp").forward(request, response);
        } else {
            response.sendRedirect("achievements");
        }
    }

    private void insertAchievement(HttpServletRequest request, HttpServletResponse response, String userId)
            throws IOException, ServletException {
        String title = request.getParameter("title");
        String type = request.getParameter("type");
        String categoryId = request.getParameter("categoryId");
        String description = request.getParameter("description");
        String dateStr = request.getParameter("date");
        boolean isPrizeWinning = request.getParameter("isPrizeWinning") != null;
        String prizeRank = isPrizeWinning ? request.getParameter("prizeRank") : null;

        Achievement newAchievement = new Achievement();
        newAchievement.setUserId(userId);
        newAchievement.setTitle(title);
        newAchievement.setType(type);
        newAchievement.setCategoryId(categoryId);
        newAchievement.setDescription(description);
        Date achievementDate;
        try {
            achievementDate = (dateStr != null && !dateStr.isEmpty()) ? Date.valueOf(dateStr) : new Date(System.currentTimeMillis());
        } catch (IllegalArgumentException e) {
            achievementDate = new Date(System.currentTimeMillis());
        }
        newAchievement.setDate(achievementDate);
        newAchievement.setPrizeRank(prizeRank);

        // Handle file upload
        handleFileUpload(request, newAchievement, userId);

        achievementDAO.addAchievement(newAchievement);
        response.sendRedirect("achievements");
    }

    private void updateAchievement(HttpServletRequest request, HttpServletResponse response, String userId)
            throws IOException, ServletException {
        String id = request.getParameter("id");
        String title = request.getParameter("title");
        String type = request.getParameter("type");
        String categoryId = request.getParameter("categoryId");
        String description = request.getParameter("description");
        String dateStr = request.getParameter("date");
        String status = request.getParameter("status");
        boolean isPrizeWinning = request.getParameter("isPrizeWinning") != null;
        String prizeRank = isPrizeWinning ? request.getParameter("prizeRank") : null;

        // Load existing achievement to preserve file info if no new upload
        Achievement existing = achievementDAO.getAchievementById(id);

        if (existing == null || !existing.getUserId().equals(userId)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "You do not have permission to modify this achievement.");
            return;
        }

        Achievement a = new Achievement();
        a.setId(id);
        a.setUserId(userId);
        a.setTitle(title);
        a.setType(type);
        a.setCategoryId(categoryId);
        a.setDescription(description);
        Date achievementDate;
        try {
            achievementDate = (dateStr != null && !dateStr.isEmpty()) ? Date.valueOf(dateStr) : new Date(System.currentTimeMillis());
        } catch (IllegalArgumentException e) {
            achievementDate = new Date(System.currentTimeMillis());
        }
        a.setDate(achievementDate);
        a.setStatus("pending"); // Reset to pending upon edit, ignoring user input
        a.setPrizeRank(prizeRank);

        // Preserve existing file info
        if (existing != null) {
            a.setDocumentUrl(existing.getDocumentUrl());
            a.setFileName(existing.getFileName());
            a.setFileType(existing.getFileType());
            a.setFileSize(existing.getFileSize());
        }

        // Handle new file upload (replaces existing)
        Part filePart = null;
        try { 
            filePart = request.getPart("certificateFile"); 
        } catch (Exception e) {
            System.err.println("Error parsing file part: " + e.getMessage());
            System.err.println("Error: " + e.getMessage());
        }

        if (filePart != null && filePart.getSize() > 0) {
            String oldUrl = existing != null ? existing.getDocumentUrl() : null;
            handleFileUpload(request, a, userId);
            // Delete old file if the upload actually succeeded and changed the URL
            if (oldUrl != null && !oldUrl.isEmpty() && !oldUrl.equals(a.getDocumentUrl())) {
                deletePhysicalFile(oldUrl);
            }
        }

        achievementDAO.updateAchievement(a);
        response.sendRedirect("achievements");
    }

    private void deleteAchievement(HttpServletRequest request, HttpServletResponse response, String userId)
            throws IOException {
        String id = request.getParameter("id");

        // Delete physical file first
        Achievement existing = achievementDAO.getAchievementById(id);
        if (existing != null && existing.getUserId().equals(userId)) {
            if (existing.getDocumentUrl() != null && !existing.getDocumentUrl().isEmpty()) {
                deletePhysicalFile(existing.getDocumentUrl());
            }
            achievementDAO.deleteAchievement(id);
        }
        response.sendRedirect("achievements");
    }

    private void downloadFile(HttpServletRequest request, HttpServletResponse response, String userId)
            throws IOException {
        String id = request.getParameter("id");
        // Delegate to FileServingServlet which already handles file resolution,
        // access control, and streaming — avoids duplicating that logic here.
        response.sendRedirect(request.getContextPath() + "/files/certificate?id=" + id + "&mode=download");
    }

    // ========================
    // File handling utilities
    // ========================

    private void handleFileUpload(HttpServletRequest request, Achievement achievement, String userId)
            throws IOException, ServletException {
        Part filePart = null;
        try { 
            filePart = request.getPart("certificateFile"); 
        } catch (Exception e) {
            System.err.println("Error parsing file part: " + e.getMessage());
            System.err.println("Error: " + e.getMessage());
        }

        if (filePart == null || filePart.getSize() == 0) {
            return; // No file uploaded
        }

        String originalName = getFileName(filePart);
        if (originalName == null || originalName.isEmpty()) {
            return;
        }

        // Validate extension
        String ext = getExtension(originalName).toLowerCase();
        boolean allowed = false;
        for (String allowedExt : ALLOWED_EXTENSIONS) {
            if (allowedExt.equals(ext)) { allowed = true; break; }
        }
        if (!allowed) {
            return; // Silently skip disallowed file types
        }

        // Create upload directory in persistent location (outside webapp)
        String userUploadDir = userId;
        Path uploadPath = Paths.get(PERSISTENT_UPLOAD_DIR, userUploadDir);
        if (!Files.exists(uploadPath)) {
            Files.createDirectories(uploadPath);
        }

        // Generate unique filename to avoid collisions
        String uniqueName = UUID.randomUUID().toString() + ext;
        Path filePath = uploadPath.resolve(uniqueName);

        // Write file (Encrypted)
        try (InputStream input = filePart.getInputStream();
             OutputStream output = Files.newOutputStream(filePath)) {
            com.jmsolutionss.utils.FileEncryptionUtil.encryptStream(input, output);
        } catch (Exception e) {
            throw new IOException("Failed to encrypt file during upload", e);
        }

        // Set file metadata on the achievement (relative to persistent dir)
        achievement.setDocumentUrl(userUploadDir + File.separator + uniqueName);
        achievement.setFileName(originalName);
        achievement.setFileType(filePart.getContentType());
        achievement.setFileSize(filePart.getSize());
    }

    private void deletePhysicalFile(String relativePath) {
        if (relativePath == null || relativePath.isEmpty()) return;
        try {
            // Try persistent location first
            Path path = Paths.get(PERSISTENT_UPLOAD_DIR, relativePath);
            if (!Files.deleteIfExists(path)) {
                // Fallback: try old webapp-relative path
                path = Paths.get(getServletContext().getRealPath(""), relativePath);
                Files.deleteIfExists(path);
            }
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
                    // Handle full path from IE/Edge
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
