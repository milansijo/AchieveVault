package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.*;
import com.jmsolutionss.models.*;
import com.jmsolutionss.utils.PasswordUtils;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.*;
import java.util.regex.Pattern;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

@WebServlet("/admin/bulk-import")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,     // 1 MB
    maxFileSize = 10 * 1024 * 1024,      // 10 MB
    maxRequestSize = 15 * 1024 * 1024    // 15 MB
)
public class AdminBulkImportServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IUserDAO userDAO;
    private transient IDepartmentDAO departmentDAO;
    private transient ICourseDAO courseDAO;

    private static final int MAX_ROWS = 1000;
    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[A-Za-z0-9+_.-]+@(.+)$");

    public void init() {
        userDAO = new UserDAO();
        departmentDAO = new DepartmentDAO();
        courseDAO = new CourseDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        User currentUser = (User) session.getAttribute("user");
        if (!"academic_admin".equals(currentUser.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied");
            return;
        }

        String action = request.getParameter("action");
        if ("template".equals(action)) {
            String type = request.getParameter("type");
            downloadTemplate(response, type);
            return;
        }

        request.getRequestDispatcher("/admin_bulk_import.jsp").forward(request, response);
    }

    private void downloadTemplate(HttpServletResponse response, String type) throws IOException {
        String fileName = ("student".equals(type) ? "Student_Template" : "Teacher_Template") + ".xlsx";
        response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        response.setHeader("Content-Disposition", "attachment; filename=\"" + fileName + "\"");

        try (Workbook workbook = new XSSFWorkbook()) {
            Sheet sheet = workbook.createSheet("Template");
            Row headerRow = sheet.createRow(0);
            
            String[] headers;
            if ("student".equals(type)) {
                headers = new String[]{"Full Name", "Email", "Admission Number", "Register Number", "Course", "Department", "Password"};
            } else {
                headers = new String[]{"Full Name", "Email", "Department", "Password"};
            }

            CellStyle headerStyle = workbook.createCellStyle();
            Font font = workbook.createFont();
            font.setBold(true);
            headerStyle.setFont(font);

            for (int i = 0; i < headers.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
                cell.setCellStyle(headerStyle);
                sheet.autoSizeColumn(i);
            }

            try (OutputStream out = response.getOutputStream()) {
                workbook.write(out);
            }
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
            
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        User currentUser = (User) session.getAttribute("user");
        if (!"academic_admin".equals(currentUser.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied");
            return;
        }

        // Defence in depth: CsrfFilter also validates this token for multipart/form-data requests
        String sessionToken = (String) session.getAttribute("csrfToken");
        String requestToken = request.getParameter("csrf_token");
        if (sessionToken == null || !sessionToken.equals(requestToken)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid or missing CSRF token");
            return;
        }

        String type = request.getParameter("type");
        if (!"student".equals(type) && !"teacher".equals(type)) {
            response.sendRedirect("bulk-import?error=Invalid import type");
            return;
        }

        Part filePart = request.getPart("file");
        if (filePart == null || filePart.getSize() == 0) {
            response.sendRedirect("bulk-import?error=No file uploaded");
            return;
        }

        List<String> errors = new ArrayList<>();
        int successCount = 0;

        try (InputStream fileContent = filePart.getInputStream();
             Workbook workbook = new XSSFWorkbook(fileContent)) {

            Sheet sheet = workbook.getSheetAt(0);
            int rowCount = sheet.getPhysicalNumberOfRows();

            if (rowCount <= 1) {
                errors.add("The uploaded file is empty or only contains headers.");
            } else if (rowCount > MAX_ROWS + 1) {
                errors.add("The file exceeds the maximum limit of " + MAX_ROWS + " rows.");
            } else {
                Row headerRow = sheet.getRow(0);
                String[] expectedHeaders;
                if ("student".equals(type)) {
                    expectedHeaders = new String[]{"Full Name", "Email", "Admission Number", "Register Number", "Course", "Department", "Password"};
                } else {
                    expectedHeaders = new String[]{"Full Name", "Email", "Department", "Password"};
                }

                boolean headerValid = true;
                if (headerRow == null) {
                    headerValid = false;
                } else {
                    for (int j = 0; j < expectedHeaders.length; j++) {
                        String cellVal = getCellValue(headerRow.getCell(j));
                        if (!expectedHeaders[j].equalsIgnoreCase(cellVal)) {
                            headerValid = false;
                            break;
                        }
                    }
                }

                if (!headerValid) {
                    errors.add("The file does not match the required template format. Please download the template and use it as the base for your data.");
                    request.setAttribute("importErrors", errors);
                    request.getRequestDispatcher("/admin_bulk_import.jsp").forward(request, response);
                    return;
                }

                // Fetch existing references for validation
                String institution = currentUser.getInstitution();
                String instId = getInstitutionIdByName(institution);
                if (instId == null) {
                    errors.add("Could not resolve institution ID for: " + institution);
                    request.setAttribute("importErrors", errors);
                    request.getRequestDispatcher("/admin_bulk_import.jsp").forward(request, response);
                    return;
                }
                
                Map<String, String> validDepts = getValidDepartments(instId);
                if (validDepts.isEmpty()) {
                    errors.add("No predefined departments exist for your institution. Please create departments first.");
                    request.setAttribute("importErrors", errors);
                    request.getRequestDispatcher("/admin_bulk_import.jsp").forward(request, response);
                    return;
                }
                Map<String, String> validCourses = getValidCourses(institution);
                Set<String> existingEmails = getExistingEmails();
                Set<String> existingAdmissionNos = getExistingAdmissionNos(institution);
                Set<String> existingRegisterNos = getExistingRegisterNos(institution);

                // For checking duplicates within the file itself
                Set<String> fileEmails = new HashSet<>();
                Set<String> fileAdmissionNos = new HashSet<>();
                Set<String> fileRegisterNos = new HashSet<>();

                List<User> usersToCreate = new ArrayList<>();

                for (int i = 1; i < rowCount; i++) {
                    Row row = sheet.getRow(i);
                    if (row == null || isRowEmpty(row)) continue;

                    String fullName = getCellValue(row.getCell(0));
                    String email = getCellValue(row.getCell(1));
                    
                    List<String> missingFields = new ArrayList<>();
                    if (fullName.isEmpty()) missingFields.add("Full Name");
                    if (email.isEmpty()) missingFields.add("Email");

                    User u = new User();
                    u.setName(fullName);
                    u.setEmail(email);
                    u.setRole("student".equals(type) ? "user" : "teacher");
                    u.setInstitution(institution);
                    u.setCreatedBy(currentUser.getId());
                    
                    String tempPwd = "";
                    boolean isValidRow = true;

                    if ("student".equals(type)) {
                        String admNo = getCellValue(row.getCell(2));
                        String regNo = getCellValue(row.getCell(3));
                        String course = getCellValue(row.getCell(4));
                        String dept = getCellValue(row.getCell(5));
                        tempPwd = getCellValue(row.getCell(6));

                        if (admNo.isEmpty()) missingFields.add("Admission Number");
                        if (regNo.isEmpty()) missingFields.add("Register Number");
                        if (course.isEmpty()) missingFields.add("Course");
                        if (dept.isEmpty()) missingFields.add("Department");
                        if (tempPwd.isEmpty()) missingFields.add("Password");

                        if (!missingFields.isEmpty()) {
                            errors.add("Row " + (i + 1) + ": Missing mandatory fields: " + String.join(", ", missingFields));
                            isValidRow = false;
                        } else {
                            if (existingAdmissionNos.contains(admNo) || fileAdmissionNos.contains(admNo)) {
                                errors.add("Row " + (i + 1) + ": Admission Number already exists or duplicated.");
                                isValidRow = false;
                            }
                            if (existingRegisterNos.contains(regNo) || fileRegisterNos.contains(regNo)) {
                                errors.add("Row " + (i + 1) + ": Register Number already exists or duplicated.");
                                isValidRow = false;
                            }
                            if (!validDepts.containsKey(dept.toLowerCase())) {
                                errors.add("Row " + (i + 1) + ": Department '" + dept + "' not found in predefined list.");
                                isValidRow = false;
                            }
                            if (!validCourses.containsKey(course.toLowerCase())) {
                                errors.add("Row " + (i + 1) + ": Course '" + course + "' not found in institution.");
                                isValidRow = false;
                            }
                            if (isValidRow) {
                                fileAdmissionNos.add(admNo);
                                fileRegisterNos.add(regNo);
                                u.setAdmissionNumber(admNo);
                                u.setRegisterNumber(regNo);
                                u.setDepartment(validDepts.get(dept.toLowerCase()));
                                u.setCourseId(validCourses.get(course.toLowerCase())); 
                            }
                        }

                    } else {
                        String dept = getCellValue(row.getCell(2));
                        tempPwd = getCellValue(row.getCell(3));
                        
                        if (dept.isEmpty()) missingFields.add("Department");
                        if (tempPwd.isEmpty()) missingFields.add("Password");

                        if (!missingFields.isEmpty()) {
                            errors.add("Row " + (i + 1) + ": Missing mandatory fields: " + String.join(", ", missingFields));
                            isValidRow = false;
                        } else {
                            if (!validDepts.containsKey(dept.toLowerCase())) {
                                errors.add("Row " + (i + 1) + ": Department '" + dept + "' not found in predefined list.");
                                isValidRow = false;
                            }
                            if (isValidRow) {
                                u.setDepartment(validDepts.get(dept.toLowerCase()));
                            }
                        }
                    }

                    if (isValidRow) {
                        String emailLower = email.toLowerCase();
                        if (!EMAIL_PATTERN.matcher(email).matches()) {
                            errors.add("Row " + (i + 1) + ": Invalid email format.");
                            isValidRow = false;
                        } else if (existingEmails.contains(emailLower) || fileEmails.contains(emailLower)) {
                            errors.add("Row " + (i + 1) + ": Email already exists or is duplicated in file.");
                            isValidRow = false;
                        } else {
                            fileEmails.add(emailLower);
                        }

                        if (!isValidPassword(tempPwd)) {
                            errors.add("Row " + (i + 1) + ": Password does not meet the required strength criteria.");
                            isValidRow = false;
                        }
                    }

                    if (isValidRow) {
                        u.setPassword(tempPwd);
                        u.setTempPassword(tempPwd);
                        usersToCreate.add(u);
                    }
                }

                // If no errors, insert all
                if (errors.isEmpty() && !usersToCreate.isEmpty()) {
                    boolean result = bulkInsertUsers(usersToCreate);
                    if (result) {
                        successCount = usersToCreate.size();
                    } else {
                        errors.add("A database error occurred during bulk insert. No accounts were created.");
                    }
                }
            }

        } catch (Exception e) {
            System.err.println("Error: " + e.getMessage());
            errors.add("Failed to process Excel file. Please ensure it matches the template.");
        }

        if (!errors.isEmpty()) {
            request.setAttribute("importErrors", errors);
            request.getRequestDispatcher("/admin_bulk_import.jsp").forward(request, response);
        } else {
            response.sendRedirect("bulk-import?success=1&count=" + successCount + "&type=" + type);
        }
    }
    
    private boolean isRowEmpty(Row row) {
        for (int c = row.getFirstCellNum(); c < row.getLastCellNum(); c++) {
            Cell cell = row.getCell(c);
            if (cell != null && cell.getCellType() != CellType.BLANK && !getCellValue(cell).isEmpty()) {
                return false;
            }
        }
        return true;
    }

    private String getCellValue(Cell cell) {
        if (cell == null) return "";
        if (cell.getCellType() == CellType.STRING) {
            return cell.getStringCellValue().trim();
        } else if (cell.getCellType() == CellType.NUMERIC) {
            double val = cell.getNumericCellValue();
            if (val == Math.floor(val)) {
                return String.valueOf((long) val);
            }
            return String.valueOf(val);
        }
        return "";
    }

    private boolean isValidPassword(String password) {
        if (password == null || password.length() < 8) return false;
        boolean hasUpper = false, hasLower = false, hasDigit = false, hasSpecial = false;
        for (char c : password.toCharArray()) {
            if (Character.isUpperCase(c)) hasUpper = true;
            else if (Character.isLowerCase(c)) hasLower = true;
            else if (Character.isDigit(c)) hasDigit = true;
            else hasSpecial = true;
        }
        return hasUpper && hasLower && hasDigit && hasSpecial;
    }

    // Database helpers
    private String getInstitutionIdByName(String name) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT id FROM institutions WHERE name = ?")) {
            ps.setString(1, name);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getString(1);
        }
        return null;
    }

    private Map<String, String> getValidDepartments(String institutionId) throws SQLException {
        Map<String, String> map = new HashMap<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT id, name FROM departments WHERE institution_id = ?")) {
            ps.setString(1, institutionId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) map.put(rs.getString("name").toLowerCase(), rs.getString("id"));
        }
        return map;
    }

    private Map<String, String> getValidCourses(String institution) throws SQLException {
        Map<String, String> map = new HashMap<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT id, name FROM courses WHERE institution = ?")) {
            ps.setString(1, institution);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                map.put(rs.getString("name").toLowerCase(), rs.getString("id"));
            }
        }
        return map;
    }

    private Set<String> getExistingEmails() throws SQLException {
        Set<String> set = new HashSet<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT email FROM users")) {
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                String e = rs.getString(1);
                if (e != null) set.add(e.toLowerCase());
            }
        }
        return set;
    }

    private Set<String> getExistingAdmissionNos(String institution) throws SQLException {
        Set<String> set = new HashSet<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT admission_number FROM users WHERE institution = ? AND admission_number IS NOT NULL")) {
            ps.setString(1, institution);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) set.add(rs.getString(1));
        }
        return set;
    }

    private Set<String> getExistingRegisterNos(String institution) throws SQLException {
        Set<String> set = new HashSet<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT register_number FROM users WHERE institution = ? AND register_number IS NOT NULL")) {
            ps.setString(1, institution);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) set.add(rs.getString(1));
        }
        return set;
    }

    private boolean bulkInsertUsers(List<User> users) {
        String sql = "INSERT INTO users (id, name, email, password, temp_password, role, institution, department, admission_number, register_number, is_active, created_by, course_id) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, TRUE, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Start transaction
            ps = conn.prepareStatement(sql);

            for (User u : users) {
                ps.setString(1, UUID.randomUUID().toString());
                ps.setString(2, u.getName());
                ps.setString(3, u.getEmail());
                ps.setString(4, PasswordUtils.hashPassword(u.getPassword()));
                ps.setString(5, u.getTempPassword());
                ps.setString(6, u.getRole());
                ps.setString(7, u.getInstitution());
                ps.setString(8, u.getDepartment());
                ps.setString(9, u.getAdmissionNumber());
                ps.setString(10, u.getRegisterNumber());
                ps.setString(11, u.getCreatedBy());
                ps.setString(12, u.getCourseId());
                ps.addBatch();
            }
            ps.executeBatch();
            conn.commit();
            return true;
        } catch (Exception e) {
            System.err.println("Error: " + e.getMessage());
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) { System.err.println("Error: " + ex.getMessage()); }
            }
            return false;
        } finally {
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try {
                if (conn != null) {
                    conn.setAutoCommit(true);
                    conn.close();
                }
            } catch (Exception e) {}
        }
    }
}
