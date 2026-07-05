package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.IUserDAO;
import com.jmsolutionss.dao.UserDAO;
import com.jmsolutionss.dao.DepartmentDAO;
import com.jmsolutionss.dao.IDepartmentDAO;
import com.jmsolutionss.dao.InstitutionDAO;
import com.jmsolutionss.dao.IInstitutionDAO;
import com.jmsolutionss.dao.IGroupDAO;
import com.jmsolutionss.dao.GroupDAO;
import com.jmsolutionss.dao.IAchievementDAO;
import com.jmsolutionss.dao.AchievementDAO;
import com.jmsolutionss.dao.ICourseDAO;
import com.jmsolutionss.dao.CourseDAO;
import com.jmsolutionss.models.Institution;
import com.jmsolutionss.models.User;
import com.jmsolutionss.models.StudentGroup;
import com.jmsolutionss.models.Achievement;
import com.jmsolutionss.models.Course;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/students")
public class AdminStudentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IUserDAO userDAO;
    private transient IDepartmentDAO departmentDAO;
    private transient IInstitutionDAO institutionDAO;
    private transient IGroupDAO groupDAO;
    private transient IAchievementDAO achievementDAO;
    private transient ICourseDAO courseDAO;

    public void init() {
        userDAO = new UserDAO();
        departmentDAO = new DepartmentDAO();
        institutionDAO = new InstitutionDAO();
        groupDAO = new GroupDAO();
        achievementDAO = new AchievementDAO();
        courseDAO = new CourseDAO();
    }

    private String getInstitutionIdByName(String name) {
        if (name == null) return null;
        List<Institution> allInstitutions = institutionDAO.getAllInstitutions();
        for (Institution inst : allInstitutions) {
            if (name.equals(inst.getName())) {
                return inst.getId();
            }
        }
        return null;
    }

    private void loadDepartments(HttpServletRequest request, User user) {
        String institutionId = getInstitutionIdByName(user.getInstitution());
        if (institutionId != null) {
            request.setAttribute("departments", departmentDAO.getDepartmentsByInstitution(institutionId));
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");
        String role = user.getRole();

        // Security check
        if (!"academic_admin".equals(role)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied");
            return;
        }

        String action = request.getParameter("action");

        if ("create".equals(action)) {
            loadDepartments(request, user);
            request.getRequestDispatcher("/admin_create_student.jsp").forward(request, response);
            return;
        }

        if ("view".equals(action)) {
            handleViewStudent(request, response, user);
            return;
        }

        // List all students from the same institution
        String institution = user.getInstitution();
        List<User> students = userDAO.getUsersByRoleAndInstitution("user", institution);
        
        request.setAttribute("students", students);
        request.getRequestDispatcher("/admin_students.jsp").forward(request, response);
    }

    private void handleViewStudent(HttpServletRequest request, HttpServletResponse response, User admin)
            throws ServletException, IOException {
        String studentId = request.getParameter("id");
        if (studentId == null || studentId.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/students");
            return;
        }

        User student = userDAO.getUserById(studentId);

        // Institution guard: student must exist, be a 'user' role, and belong to admin's institution
        if (student == null || !"user".equals(student.getRole())
                || !admin.getInstitution().equals(student.getInstitution())) {
            response.sendRedirect(request.getContextPath() + "/admin/students?error=unauthorized");
            return;
        }

        // Load group assignment
        StudentGroup group = groupDAO.getGroupForStudent(studentId);
        request.setAttribute("studentGroup", group);

        // Load course info if courseId is set
        if (student.getCourseId() != null && !student.getCourseId().isEmpty()) {
            Course course = courseDAO.getCourseById(student.getCourseId());
            request.setAttribute("studentCourse", course);
        }

        // Load achievements
        List<Achievement> achievements = achievementDAO.getAchievementsByUserId(studentId);
        request.setAttribute("achievements", achievements);

        // Summary stats
        int totalPoints = 0;
        int approvedCount = 0;
        int pendingCount = 0;
        int rejectedCount = 0;
        for (Achievement a : achievements) {
            if ("approved".equals(a.getStatus()) || "verified".equals(a.getStatus())) {
                approvedCount++;
                totalPoints += a.getActivityPoints();
            } else if ("pending".equals(a.getStatus()) || "forwarded".equals(a.getStatus())) {
                pendingCount++;
            } else if ("rejected".equals(a.getStatus())) {
                rejectedCount++;
            }
        }
        request.setAttribute("totalPoints", totalPoints);
        request.setAttribute("approvedCount", approvedCount);
        request.setAttribute("pendingCount", pendingCount);
        request.setAttribute("rejectedCount", rejectedCount);

        loadDepartments(request, admin);
        request.setAttribute("student", student);
        request.getRequestDispatcher("/admin_student_profile.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User currentUser = (User) session.getAttribute("user");
        String role = currentUser.getRole();

        // Security check
        if (!"academic_admin".equals(role)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied");
            return;
        }

        String action = request.getParameter("action");

        if ("create".equals(action)) {
            handleCreateStudent(request, response, currentUser);
        } else if ("delete".equals(action)) {
            handleDeleteStudent(request, response, currentUser);
        } else if ("update_profile".equals(action)) {
            handleUpdateProfile(request, response, currentUser);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/students");
        }
    }

    private void handleCreateStudent(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws ServletException, IOException {
        
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirm_password");
        String department = request.getParameter("department");
        String admissionNumber = request.getParameter("admission_number");
        String registerNumber = request.getParameter("register_number");

        String courseId = request.getParameter("course_id");

        // Validation
        if (name == null || name.trim().isEmpty()) {
            loadDepartments(request, currentUser);
            request.setAttribute("error", "Name is required.");
            request.getRequestDispatcher("/admin_create_student.jsp").forward(request, response);
            return;
        }
        if (email == null || email.trim().isEmpty()) {
            loadDepartments(request, currentUser);
            request.setAttribute("error", "Email is required.");
            request.getRequestDispatcher("/admin_create_student.jsp").forward(request, response);
            return;
        }
        if (department == null || department.trim().isEmpty()) {
            loadDepartments(request, currentUser);
            request.setAttribute("error", "Department is required.");
            request.getRequestDispatcher("/admin_create_student.jsp").forward(request, response);
            return;
        }
        if (courseId == null || courseId.trim().isEmpty()) {
            loadDepartments(request, currentUser);
            request.setAttribute("error", "Course is required.");
            request.getRequestDispatcher("/admin_create_student.jsp").forward(request, response);
            return;
        }
        if (admissionNumber == null || admissionNumber.trim().isEmpty()) {
            loadDepartments(request, currentUser);
            request.setAttribute("error", "Admission Number is required.");
            request.getRequestDispatcher("/admin_create_student.jsp").forward(request, response);
            return;
        }
        if (registerNumber == null || registerNumber.trim().isEmpty()) {
            loadDepartments(request, currentUser);
            request.setAttribute("error", "Register Number is required.");
            request.getRequestDispatcher("/admin_create_student.jsp").forward(request, response);
            return;
        }
        if (password == null || password.trim().isEmpty()) {
            loadDepartments(request, currentUser);
            request.setAttribute("error", "Password is required.");
            request.getRequestDispatcher("/admin_create_student.jsp").forward(request, response);
            return;
        }
        if (confirmPassword == null || confirmPassword.trim().isEmpty()) {
            loadDepartments(request, currentUser);
            request.setAttribute("error", "Confirm Password is required.");
            request.getRequestDispatcher("/admin_create_student.jsp").forward(request, response);
            return;
        }

        // Password matching validation
        if (!password.equals(confirmPassword)) {
            loadDepartments(request, currentUser);
            request.setAttribute("error", "Passwords do not match.");
            request.getRequestDispatcher("/admin_create_student.jsp").forward(request, response);
            return;
        }

        // Check email uniqueness
        if (userDAO.isEmailExists(email.trim())) {
            loadDepartments(request, currentUser);
            request.setAttribute("error", "A user with this email already exists.");
            request.getRequestDispatcher("/admin_create_student.jsp").forward(request, response);
            return;
        }

        User newStudent = new User();
        newStudent.setName(name.trim());
        newStudent.setEmail(email.trim());
        newStudent.setPassword(password.trim()); 
        newStudent.setRole("user"); // student role
        newStudent.setInstitution(currentUser.getInstitution());
        newStudent.setDepartment(department != null ? department.trim() : "");
        newStudent.setCourseId(courseId != null ? courseId.trim() : "");
        newStudent.setAdmissionNumber(admissionNumber.trim());
        newStudent.setRegisterNumber(registerNumber.trim());

        boolean success = userDAO.createUserWithRole(newStudent, currentUser.getId());
        
        if (success) {
            response.sendRedirect(request.getContextPath() + "/admin/students?success=created");
        } else {
            loadDepartments(request, currentUser);
            request.setAttribute("error", "Failed to create Student. Please try again.");
            request.getRequestDispatcher("/admin_create_student.jsp").forward(request, response);
        }
    }
    private void handleDeleteStudent(HttpServletRequest request, HttpServletResponse response, User admin) throws IOException {
        String studentId = request.getParameter("id");
        if (studentId == null || studentId.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/students?error=unauthorized");
            return;
        }

        User student = userDAO.getUserById(studentId);
        // Scope check: Student must exist, be a 'user' role, and belong to admin's institution
        if (student == null || !"user".equals(student.getRole()) || !admin.getInstitution().equals(student.getInstitution())) {
            response.sendRedirect(request.getContextPath() + "/admin/students?error=unauthorized");
            return;
        }

        boolean success = userDAO.deleteUser(studentId);
        if (success) {
            response.sendRedirect(request.getContextPath() + "/admin/students?success=deleted");
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/students?error=delete_failed");
        }
    }

    private void handleUpdateProfile(HttpServletRequest request, HttpServletResponse response, User currentUser) throws IOException, ServletException {
        String studentId = request.getParameter("studentId");
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String department = request.getParameter("department");
        String admissionNumber = request.getParameter("admission_number");
        String registerNumber = request.getParameter("register_number");

        if (studentId != null) {
            User student = userDAO.getUserById(studentId);
            // Security check: Must belong to same institution
            if (student != null && "user".equals(student.getRole()) && student.getInstitution().equals(currentUser.getInstitution())) {
                student.setName(name != null && !name.trim().isEmpty() ? name.trim() : student.getName());
                student.setEmail(email != null && !email.trim().isEmpty() ? email.trim() : student.getEmail());
                student.setDepartment(department != null && !department.trim().isEmpty() ? department.trim() : student.getDepartment());
                student.setAdmissionNumber(admissionNumber != null && !admissionNumber.trim().isEmpty() ? admissionNumber.trim() : student.getAdmissionNumber());
                student.setRegisterNumber(registerNumber != null && !registerNumber.trim().isEmpty() ? registerNumber.trim() : student.getRegisterNumber());
                
                boolean success = userDAO.updateUser(student);
                if (success) {
                    response.sendRedirect(request.getContextPath() + "/admin/students?action=view&id=" + studentId + "&success=profileUpdated");
                } else {
                    response.sendRedirect(request.getContextPath() + "/admin/students?action=view&id=" + studentId + "&error=updateFailed");
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/students?error=unauthorized");
            }
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/students");
        }
    }
}
