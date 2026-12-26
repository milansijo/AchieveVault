package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.*;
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

@WebServlet("/superadmin/users")
public class UserManagementServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IUserDAO userDAO;
    private transient IInstitutionDAO institutionDAO;

    public void init() {
        userDAO = new UserDAO();
        institutionDAO = new InstitutionDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Role guard
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        User currentUser = (User) session.getAttribute("user");
        if (!"super_admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String action = request.getParameter("action");

        // Fetch institution list — used by both listing page (filter dropdown) and create form
        List<Institution> institutions = institutionDAO.getAllInstitutions();
        request.setAttribute("institutionList", institutions);

        if ("create".equals(action)) {
            // Show create user form
            String role = request.getParameter("role");
            request.setAttribute("createRole", role != null ? role : "teacher");
            request.getRequestDispatcher("/superadmin_create_user.jsp").forward(request, response);
        } else {
            // List all users by role globally (Super Admins oversee all institutions)
            List<User> teachers = userDAO.getAllUsersByRole("teacher");
            List<User> admins = userDAO.getAllUsersByRole("academic_admin");
            List<User> students = userDAO.getAllUsersByRole("user");

            request.setAttribute("teachers", teachers);
            request.setAttribute("admins", admins);
            request.setAttribute("students", students);
            request.getRequestDispatcher("/superadmin_users.jsp").forward(request, response);
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Role guard
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        User currentUser = (User) session.getAttribute("user");
        if (!"super_admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String action = request.getParameter("action");

        if ("create".equals(action)) {
            handleCreateUser(request, response, currentUser);
        } else if ("deactivate".equals(action)) {
            handleDeactivate(request, response, currentUser);
        } else if ("activate".equals(action)) {
            handleActivate(request, response, currentUser);
        } else if ("resetPassword".equals(action)) {
            handleResetPassword(request, response);
        } else if ("editAdmin".equals(action)) {
            handleEditAdmin(request, response);
        } else if ("delete".equals(action)) {
            handleDelete(request, response, currentUser);
        } else {
            response.sendRedirect(request.getContextPath() + "/superadmin/users");
        }
    }

    private void handleCreateUser(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws ServletException, IOException {
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String role = request.getParameter("role");
        String institution = request.getParameter("institution");

        String confirmPassword = request.getParameter("confirm_password");

        String department = request.getParameter("department");
        String admissionNumber = request.getParameter("admission_number");
        String registerNumber = request.getParameter("register_number");


        // Validation
        boolean isMissingFields = name == null || name.trim().isEmpty() || email == null || email.trim().isEmpty()
                || password == null || password.trim().isEmpty() || role == null || institution == null || institution.trim().isEmpty();

        if (isMissingFields) {
            request.setAttribute("error", "All required fields must be filled.");
            request.setAttribute("createRole", role);
            List<Institution> institutions = institutionDAO.getAllInstitutions();
            request.setAttribute("institutionList", institutions);
            request.getRequestDispatcher("/superadmin_create_user.jsp").forward(request, response);
            return;
        }

        if (!password.equals(confirmPassword)) {
            request.setAttribute("error", "Passwords do not match.");
            request.setAttribute("createRole", role);
            List<Institution> institutions = institutionDAO.getAllInstitutions();
            request.setAttribute("institutionList", institutions);
            request.getRequestDispatcher("/superadmin_create_user.jsp").forward(request, response);
            return;
        }

        if (!com.jmsolutionss.utils.PasswordUtils.isValidPassword(password.trim())) {
            request.setAttribute("error", "Password must be at least 8 characters long and contain uppercase, lowercase, digit, and special character.");
            request.setAttribute("createRole", role);
            List<Institution> institutions = institutionDAO.getAllInstitutions();
            request.setAttribute("institutionList", institutions);
            request.getRequestDispatcher("/superadmin_create_user.jsp").forward(request, response);
            return;
        }

        // Validate institution selection
        if (institution == null || institution.trim().isEmpty()) {
            request.setAttribute("error", "Please select an institution.");
            request.setAttribute("createRole", role);
            List<Institution> institutions = institutionDAO.getAllInstitutions();
            request.setAttribute("institutionList", institutions);
            request.getRequestDispatcher("/superadmin_create_user.jsp").forward(request, response);
            return;
        }

        // Only allow creating teacher, academic_admin or user
        if (!"teacher".equals(role) && !"academic_admin".equals(role) && !"user".equals(role)) {
            request.setAttribute("error", "Invalid role specified.");
            request.setAttribute("createRole", "teacher");
            List<Institution> institutions = institutionDAO.getAllInstitutions();
            request.setAttribute("institutionList", institutions);
            request.getRequestDispatcher("/superadmin_create_user.jsp").forward(request, response);
            return;
        }

        // Check email uniqueness
        if (userDAO.isEmailExists(email.trim())) {
            request.setAttribute("error", "A user with this email already exists.");
            request.setAttribute("createRole", role);
            List<Institution> institutions = institutionDAO.getAllInstitutions();
            request.setAttribute("institutionList", institutions);
            request.getRequestDispatcher("/superadmin_create_user.jsp").forward(request, response);
            return;
        }

        User newUser = new User();
        newUser.setName(name.trim());
        newUser.setEmail(email.trim());
        newUser.setPassword(password.trim());
        newUser.setRole(role);
        newUser.setInstitution(institution.trim());

        // Academic Admins do not have a department assignment
        if ("teacher".equals(role) || "user".equals(role)) {
            newUser.setDepartment(department.trim());
            
            if ("user".equals(role)) {
                newUser.setAdmissionNumber(admissionNumber.trim());
                newUser.setRegisterNumber(registerNumber.trim());
            }
        } else {
            newUser.setDepartment("");
        }

        boolean success = userDAO.createUserWithRole(newUser, currentUser.getId());
        if (success) {
            response.sendRedirect(request.getContextPath() + "/superadmin/users?success=created");
        } else {
            request.setAttribute("error", "Failed to create user. Please try again.");
            request.setAttribute("createRole", role);
            List<Institution> institutions = institutionDAO.getAllInstitutions();
            request.setAttribute("institutionList", institutions);
            request.getRequestDispatcher("/superadmin_create_user.jsp").forward(request, response);
        }
    }

    private void handleDeactivate(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws IOException {
        String userId = request.getParameter("userId");
        // Super Admin cannot deactivate themselves
        if (userId != null && !userId.equals(currentUser.getId())) {
            userDAO.deactivateUser(userId);
        }
        response.sendRedirect(request.getContextPath() + "/superadmin/users?success=deactivated");
    }

    private void handleActivate(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws IOException {
        String userId = request.getParameter("userId");
        if (userId != null) {
            userDAO.activateUser(userId);
        }
        response.sendRedirect(request.getContextPath() + "/superadmin/users?success=activated");
    }

    private void handleResetPassword(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String userId = request.getParameter("userId");
        String newPassword = request.getParameter("newPassword");
        if (userId != null && newPassword != null && com.jmsolutionss.utils.PasswordUtils.isValidPassword(newPassword.trim())) {
            userDAO.resetPassword(userId, newPassword.trim());
            response.sendRedirect(request.getContextPath() + "/superadmin/users?success=passwordReset");
        } else {
            response.sendRedirect(request.getContextPath() + "/superadmin/users?error=invalidPassword");
        }
    }

    private void handleDelete(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws IOException {
        String userId = request.getParameter("userId");
        // Super Admin cannot delete themselves or other super_admin accounts
        if (userId != null && !userId.trim().isEmpty() && !userId.equals(currentUser.getId())) {
            User target = userDAO.getUserById(userId);
            if (target != null && !"super_admin".equals(target.getRole())) {
                userDAO.deleteUser(userId);
                response.sendRedirect(request.getContextPath() + "/superadmin/users?success=deleted");
                return;
            }
        }
        response.sendRedirect(request.getContextPath() + "/superadmin/users?error=deleteFailed");
    }

    private void handleEditAdmin(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String userId = request.getParameter("userId");
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String institution = request.getParameter("institution");

        if (userId != null && name != null && email != null && institution != null) {
            User targetAdmin = userDAO.getUserById(userId);
            if (targetAdmin != null && "academic_admin".equals(targetAdmin.getRole())) {
                targetAdmin.setName(name.trim());
                targetAdmin.setEmail(email.trim());
                targetAdmin.setInstitution(institution.trim());
                boolean success = userDAO.updateUser(targetAdmin);
                if (success) {
                    response.sendRedirect(request.getContextPath() + "/superadmin/users?success=adminEdited");
                } else {
                    response.sendRedirect(request.getContextPath() + "/superadmin/users?error=updateFailed");
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/superadmin/users?error=invalidAdmin");
            }
        } else {
            response.sendRedirect(request.getContextPath() + "/superadmin/users");
        }
    }
}
