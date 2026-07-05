package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.CourseDAO;
import com.jmsolutionss.dao.ICourseDAO;
import com.jmsolutionss.dao.DepartmentDAO;
import com.jmsolutionss.dao.IDepartmentDAO;
import com.jmsolutionss.dao.InstitutionDAO;
import com.jmsolutionss.dao.IInstitutionDAO;
import com.jmsolutionss.models.Course;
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

@WebServlet("/admin/courses")
public class AdminCourseServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient ICourseDAO courseDAO;
    private transient IDepartmentDAO departmentDAO;
    private transient IInstitutionDAO institutionDAO;

    public void init() {
        courseDAO = new CourseDAO();
        departmentDAO = new DepartmentDAO();
        institutionDAO = new InstitutionDAO();
    }

    private String getInstitutionIdByName(String name) {
        List<Institution> allInstitutions = institutionDAO.getAllInstitutions();
        for (Institution inst : allInstitutions) {
            if (inst.getName().equals(name)) {
                return inst.getId();
            }
        }
        return null;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // --- Role guard ---
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        User currentUser = (User) session.getAttribute("user");
        if (!"academic_admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        // Institution from session — the ONLY source of truth
        String institution = currentUser.getInstitution();
        if (institution == null || institution.isEmpty()) {
            request.setAttribute("error", "Your account has no institution assigned. Please contact the Super Admin.");
            request.getRequestDispatcher("/admin_courses.jsp").forward(request, response);
            return;
        }

        String institutionId = getInstitutionIdByName(institution);
        if (institutionId != null) {
            List<Department> departmentList = departmentDAO.getDepartmentsByInstitution(institutionId);
            request.setAttribute("departments", departmentList);
        }

        String action = request.getParameter("action");

        if ("edit".equals(action)) {
            // Load a specific course for editing — with institution guard
            String courseId = request.getParameter("courseId");
            if (courseId == null || courseId.isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/admin/courses");
                return;
            }
            Course course = courseDAO.getCourseById(courseId);
            // Institution guard: verify the course belongs to this admin's institution
            if (course == null || !institution.equals(course.getInstitution())) {
                response.sendRedirect(request.getContextPath() + "/admin/courses?error=unauthorized");
                return;
            }
            request.setAttribute("editCourse", course);
        }

        // Always load the full course list for this institution
        List<Course> courses = courseDAO.getCoursesByInstitution(institution);
        request.setAttribute("courses", courses);
        request.setAttribute("institution", institution);

        request.getRequestDispatcher("/admin_courses.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // --- Role guard ---
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        User currentUser = (User) session.getAttribute("user");
        if (!"academic_admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        // Institution from session — NEVER from form
        String institution = currentUser.getInstitution();
        String action = request.getParameter("action");

        if ("add".equals(action)) {
            handleAdd(request, response, currentUser, institution);
        } else if ("update".equals(action)) {
            handleUpdate(request, response, currentUser, institution);
        } else if ("delete".equals(action)) {
            handleDelete(request, response, currentUser, institution);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/courses");
        }
    }

    private void handleAdd(HttpServletRequest request, HttpServletResponse response,
                           User admin, String institution) throws IOException {
        String name = request.getParameter("name");
        String department = request.getParameter("department");
        String description = request.getParameter("description");

        if (name == null || name.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/courses?error=name_required");
            return;
        }

        if (courseDAO.checkCourseExists(institution, department != null ? department.trim() : "", name.trim())) {
            response.sendRedirect(request.getContextPath() + "/admin/courses?error=duplicate_course");
            return;
        }

        Course course = new Course();
        course.setInstitution(institution); // Always from session
        course.setDepartment(department != null ? department.trim() : "");
        course.setName(name.trim());
        course.setDescription(description != null ? description.trim() : "");
        course.setCreatedBy(admin.getId());

        boolean success = courseDAO.createCourse(course);
        if (success) {
            response.sendRedirect(request.getContextPath() + "/admin/courses?success=added");
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/courses?error=add_failed");
        }
    }

    private void handleUpdate(HttpServletRequest request, HttpServletResponse response,
                              User admin, String institution) throws IOException {
        String courseId = request.getParameter("courseId");
        if (courseId == null || courseId.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/courses?error=missing_id");
            return;
        }

        // Institution guard: fetch course and verify ownership
        Course existing = courseDAO.getCourseById(courseId);
        if (existing == null || !institution.equals(existing.getInstitution())) {
            response.sendRedirect(request.getContextPath() + "/admin/courses?error=unauthorized");
            return;
        }

        String name = request.getParameter("name");
        String department = request.getParameter("department");
        String description = request.getParameter("description");

        if (name == null || name.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/courses?error=name_required");
            return;
        }

        String trimName = name.trim();
        String trimDept = department != null ? department.trim() : "";
        
        // If they changed the name or department, check for duplicates
        if (!trimName.equalsIgnoreCase(existing.getName()) || !trimDept.equalsIgnoreCase(existing.getDepartment())) {
            if (courseDAO.checkCourseExists(institution, trimDept, trimName)) {
                response.sendRedirect(request.getContextPath() + "/admin/courses?error=duplicate_course");
                return;
            }
        }

        existing.setDepartment(trimDept);
        existing.setName(trimName);
        existing.setDescription(description != null ? description.trim() : "");

        boolean success = courseDAO.updateCourse(existing);
        if (success) {
            response.sendRedirect(request.getContextPath() + "/admin/courses?success=updated");
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/courses?error=update_failed");
        }
    }

    private void handleDelete(HttpServletRequest request, HttpServletResponse response,
                              User admin, String institution) throws IOException {
        String courseId = request.getParameter("courseId");
        if (courseId == null || courseId.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/courses?error=missing_id");
            return;
        }

        // Institution guard: fetch course and verify ownership
        Course existing = courseDAO.getCourseById(courseId);
        if (existing == null || !institution.equals(existing.getInstitution())) {
            response.sendRedirect(request.getContextPath() + "/admin/courses?error=unauthorized");
            return;
        }

        boolean success = courseDAO.deleteCourse(courseId);
        if (success) {
            response.sendRedirect(request.getContextPath() + "/admin/courses?success=deleted");
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/courses?error=delete_failed");
        }
    }
}
