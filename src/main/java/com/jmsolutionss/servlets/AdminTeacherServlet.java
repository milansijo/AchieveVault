package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.IUserDAO;
import com.jmsolutionss.dao.UserDAO;
import com.jmsolutionss.dao.DepartmentDAO;
import com.jmsolutionss.dao.IDepartmentDAO;
import com.jmsolutionss.dao.InstitutionDAO;
import com.jmsolutionss.dao.IInstitutionDAO;
import com.jmsolutionss.models.Department;
import com.jmsolutionss.models.Institution;
import com.jmsolutionss.models.User;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/teachers")
public class AdminTeacherServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IUserDAO userDAO;
    private transient IDepartmentDAO departmentDAO;
    private transient IInstitutionDAO institutionDAO;

    public void init() {
        userDAO = new UserDAO();
        departmentDAO = new DepartmentDAO();
        institutionDAO = new InstitutionDAO();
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
            request.getRequestDispatcher("/admin_create_teacher.jsp").forward(request, response);
            return;
        }

        // List all teachers from the same institution
        String institution = user.getInstitution();
        List<User> teachers = userDAO.getUsersByRoleAndInstitution("teacher", institution);
        
        loadDepartments(request, user);
        request.setAttribute("teachers", teachers);
        request.getRequestDispatcher("/admin_teachers.jsp").forward(request, response);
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
            handleCreateTeacher(request, response, currentUser);
        } else if ("update_profile".equals(action)) {
            handleUpdateProfile(request, response, currentUser);
        } else if ("delete".equals(action)) {
            handleDeleteTeacher(request, response, currentUser);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/teachers");
        }
    }

    private void handleCreateTeacher(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws ServletException, IOException {
        
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirm_password");
        String department = request.getParameter("department");

        // Validation
        if (name == null || name.trim().isEmpty() || email == null || email.trim().isEmpty()
                || password == null || password.trim().isEmpty() || confirmPassword == null || confirmPassword.trim().isEmpty()) {
            loadDepartments(request, currentUser);
            request.setAttribute("error", "All required fields must be filled.");
            request.getRequestDispatcher("/admin_create_teacher.jsp").forward(request, response);
            return;
        }

        // Password matching validation
        if (!password.equals(confirmPassword)) {
            loadDepartments(request, currentUser);
            request.setAttribute("error", "Passwords do not match.");
            request.getRequestDispatcher("/admin_create_teacher.jsp").forward(request, response);
            return;
        }

        // Check email uniqueness
        if (userDAO.isEmailExists(email.trim())) {
            loadDepartments(request, currentUser);
            request.setAttribute("error", "A user with this email already exists.");
            request.getRequestDispatcher("/admin_create_teacher.jsp").forward(request, response);
            return;
        }

        User newTeacher = new User();
        newTeacher.setName(name.trim());
        newTeacher.setEmail(email.trim());
        newTeacher.setPassword(password.trim()); // In a real app, hash this password
        newTeacher.setRole("teacher");
        // Institution is automatically assigned from Academic Admin
        newTeacher.setInstitution(currentUser.getInstitution());
        newTeacher.setDepartment(department != null ? department.trim() : "");

        boolean success = userDAO.createUserWithRole(newTeacher, currentUser.getId());
        
        if (success) {
            response.sendRedirect(request.getContextPath() + "/admin/teachers?success=created");
        } else {
            loadDepartments(request, currentUser);
            request.setAttribute("error", "Failed to create Teacher. Please try again.");
            request.getRequestDispatcher("/admin_create_teacher.jsp").forward(request, response);
        }
    }

    private void handleUpdateProfile(HttpServletRequest request, HttpServletResponse response, User currentUser) throws IOException, ServletException {
        String teacherId = request.getParameter("teacherId");
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String department = request.getParameter("department");

        if (teacherId != null) {
            User teacher = userDAO.getUserById(teacherId);
            // Security check: Must belong to same institution
            if (teacher != null && "teacher".equals(teacher.getRole()) && teacher.getInstitution().equals(currentUser.getInstitution())) {
                teacher.setName(name != null && !name.trim().isEmpty() ? name.trim() : teacher.getName());
                teacher.setEmail(email != null && !email.trim().isEmpty() ? email.trim() : teacher.getEmail());
                teacher.setDepartment(department != null && !department.trim().isEmpty() ? department.trim() : teacher.getDepartment());
                
                boolean success = userDAO.updateUser(teacher);
                if (success) {
                    response.sendRedirect(request.getContextPath() + "/admin/teachers?success=profileUpdated");
                } else {
                    response.sendRedirect(request.getContextPath() + "/admin/teachers?error=updateFailed");
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/teachers?error=unauthorized");
            }
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/teachers");
        }
    }

    private void handleDeleteTeacher(HttpServletRequest request, HttpServletResponse response, User admin) throws IOException {
        String teacherId = request.getParameter("id");
        if (teacherId == null || teacherId.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/teachers?error=unauthorized");
            return;
        }

        User teacher = userDAO.getUserById(teacherId);
        // Security check: Must belong to same institution
        if (teacher != null && "teacher".equals(teacher.getRole()) && teacher.getInstitution().equals(admin.getInstitution())) {
            boolean success = userDAO.deleteUser(teacherId);
            if (success) {
                response.sendRedirect(request.getContextPath() + "/admin/teachers?success=deleted");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/teachers?error=delete_failed");
            }
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/teachers?error=unauthorized");
        }
    }
}
