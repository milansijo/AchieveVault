package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.*;
import com.jmsolutionss.models.Course;
import com.jmsolutionss.models.Department;
import com.jmsolutionss.models.StudentGroup;
import com.jmsolutionss.models.User;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/groups")
public class AdminGroupServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IGroupDAO groupDAO;
    private transient IUserDAO userDAO;
    private transient IDepartmentDAO departmentDAO;
    private transient IInstitutionDAO institutionDAO;
    private transient ICourseDAO courseDAO;

    public void init() {
        groupDAO = new GroupDAO();
        userDAO = new UserDAO();
        departmentDAO = new DepartmentDAO();
        institutionDAO = new InstitutionDAO();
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
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        // Institution is always the admin's own — no selection needed
        String institution = currentUser.getInstitution();
        if (institution == null || institution.isEmpty()) {
            request.setAttribute("error", "Your account has no institution assigned. Please contact the Super Admin.");
            request.getRequestDispatcher("/admin_groups.jsp").forward(request, response);
            return;
        }

        String action = request.getParameter("action");

        if ("detail".equals(action)) {
            showGroupDetail(request, response, currentUser);
        } else {
            // List all groups for this admin's institution
            List<StudentGroup> groups = groupDAO.getGroupsByInstitution(institution);
            int unassignedCount = groupDAO.getUnassignedStudents(institution).size();

            // Get departments and courses for the create group modal dropdown
            String institutionId = getInstitutionId(institution);
            List<Department> departments = (institutionId != null) ?
                departmentDAO.getDepartmentsByInstitution(institutionId) : List.of();
            List<Course> courses = courseDAO.getCoursesByInstitution(institution);

            request.setAttribute("groups", groups);
            request.setAttribute("unassignedCount", unassignedCount);
            request.setAttribute("departments", departments);
            request.setAttribute("courses", courses);
            request.setAttribute("showList", true);
            request.getRequestDispatcher("/admin_groups.jsp").forward(request, response);
        }
    }

    private void showGroupDetail(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws ServletException, IOException {
        String groupId = request.getParameter("groupId");
        if (groupId == null || groupId.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/groups");
            return;
        }

        StudentGroup group = groupDAO.getGroupById(groupId);
        // Institution guard: admin can only view groups from their own institution
        if (group == null || !group.getInstitution().equals(currentUser.getInstitution())) {
            response.sendRedirect(request.getContextPath() + "/admin/groups?error=notfound");
            return;
        }

        List<User> members = groupDAO.getStudentsByGroupId(groupId);

        // Filter unassigned students by the group's department
        List<User> unassigned;
        if (group.getDepartment() != null && !group.getDepartment().isEmpty()) {
            unassigned = groupDAO.getUnassignedStudentsByDepartment(currentUser.getInstitution(), group.getDepartment());
        } else {
            unassigned = groupDAO.getUnassignedStudents(currentUser.getInstitution());
        }

        List<User> assignedTeachers = groupDAO.getTeachersByGroupId(groupId);
        List<User> allTeachers;
        if (group.getDepartment() != null && !group.getDepartment().isEmpty()) {
            allTeachers = userDAO.getUsersByRoleInstitutionAndDepartment("teacher", currentUser.getInstitution(), group.getDepartment());
        } else {
            allTeachers = userDAO.getUsersByRoleAndInstitution("teacher", currentUser.getInstitution());
        }

        // Remove already-assigned teachers from the available list
        allTeachers.removeIf(t -> assignedTeachers.stream().anyMatch(at -> at.getId().equals(t.getId())));

        request.setAttribute("group", group);
        request.setAttribute("members", members);
        request.setAttribute("unassigned", unassigned);
        request.setAttribute("assignedTeachers", assignedTeachers);
        request.setAttribute("availableTeachers", allTeachers);

        request.getRequestDispatcher("/admin_group_detail.jsp").forward(request, response);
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
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String action = request.getParameter("action");

        if ("createGroup".equals(action)) {
            handleCreateGroup(request, response, currentUser);
        } else if ("updateGroup".equals(action)) {
            handleUpdateGroup(request, response, currentUser);
        } else if ("addStudents".equals(action)) {
            handleAddStudents(request, response, currentUser);
        } else if ("removeStudent".equals(action)) {
            handleRemoveStudent(request, response, currentUser);
        } else if ("assignTeacher".equals(action)) {
            handleAssignTeacher(request, response, currentUser);
        } else if ("unassignTeacher".equals(action)) {
            handleUnassignTeacher(request, response, currentUser);
        } else if ("archive".equals(action)) {
            handleArchive(request, response, currentUser);
        } else if ("unarchive".equals(action)) {
            handleUnarchive(request, response, currentUser);
        } else if ("delete".equals(action)) {
            handleDelete(request, response, currentUser);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/groups");
        }
    }

    // --- Institution guard helper: verify group belongs to admin's institution ---
    private boolean verifyGroupOwnership(String groupId, User admin) {
        if (groupId == null) return false;
        StudentGroup group = groupDAO.getGroupById(groupId);
        return group != null && group.getInstitution().equals(admin.getInstitution());
    }

    // --- Resolve institution name → institution ID for department lookup ---
    private String getInstitutionId(String institutionName) {
        if (institutionName == null) return null;
        var institutions = institutionDAO.getAllInstitutions();
        for (var inst : institutions) {
            if (institutionName.equals(inst.getName())) {
                return inst.getId();
            }
        }
        return null;
    }

    private void handleCreateGroup(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws IOException {
        StudentGroup group = new StudentGroup();
        String groupName = request.getParameter("groupName");
        String course = request.getParameter("course");
        String startYear = request.getParameter("startYear");
        String endYear = request.getParameter("endYear");
        
        String academicYear = startYear + "-" + endYear;

        group.setGroupName(groupName);
        group.setCourse(course);
        group.setAcademicYear(academicYear);
        group.setDescription(request.getParameter("description"));
        group.setDepartment(request.getParameter("department"));
        // Always use admin's own institution — never from form
        group.setInstitution(currentUser.getInstitution());
        group.setCreatedBy(currentUser.getId());

        groupDAO.createGroup(group);
        response.sendRedirect(request.getContextPath() + "/admin/groups?success=created");
    }

    private void handleUpdateGroup(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws IOException {
        String groupId = request.getParameter("groupId");
        if (!verifyGroupOwnership(groupId, currentUser)) {
            response.sendRedirect(request.getContextPath() + "/admin/groups?error=unauthorized");
            return;
        }

        StudentGroup group = groupDAO.getGroupById(groupId);
        if (group != null) {
            String groupName = request.getParameter("groupName");
            String description = request.getParameter("description");
            
            group.setGroupName(groupName);
            group.setDescription(description);
            
            groupDAO.updateGroup(group);
            response.sendRedirect(request.getContextPath() + "/admin/groups?success=updated");
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/groups?error=notfound");
        }
    }

    private void handleAddStudents(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws IOException {
        String groupId = request.getParameter("groupId");
        if (!verifyGroupOwnership(groupId, currentUser)) {
            response.sendRedirect(request.getContextPath() + "/admin/groups?error=unauthorized");
            return;
        }
        String[] studentIds = request.getParameterValues("studentIds");
        if (studentIds != null) {
            StudentGroup group = groupDAO.getGroupById(groupId);
            for (String sid : studentIds) {
                User student = userDAO.getUserById(sid);
                if (student != null) {
                    boolean deptMatches = group.getDepartment() == null || group.getDepartment().isEmpty() 
                            || group.getDepartment().equals(student.getDepartment())
                            || group.getDepartment().equals(student.getDepartmentName())
                            || (group.getDepartmentName() != null && group.getDepartmentName().equals(student.getDepartmentName()));
                    if (deptMatches) {
                        groupDAO.addStudentToGroup(groupId, sid);
                    }
                }
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/groups?action=detail&groupId=" + groupId + "&success=studentsAdded");
    }

    private void handleRemoveStudent(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws IOException {
        String groupId = request.getParameter("groupId");
        if (!verifyGroupOwnership(groupId, currentUser)) {
            response.sendRedirect(request.getContextPath() + "/admin/groups?error=unauthorized");
            return;
        }
        String userId = request.getParameter("userId");
        if (userId != null) {
            groupDAO.removeStudentFromGroup(userId);
        }
        response.sendRedirect(request.getContextPath() + "/admin/groups?action=detail&groupId=" + groupId + "&success=studentRemoved");
    }

    private void handleAssignTeacher(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws IOException {
        String groupId = request.getParameter("groupId");
        if (!verifyGroupOwnership(groupId, currentUser)) {
            response.sendRedirect(request.getContextPath() + "/admin/groups?error=unauthorized");
            return;
        }
        String teacherId = request.getParameter("teacherId");
        if (teacherId != null) {
            StudentGroup group = groupDAO.getGroupById(groupId);
            User teacher = userDAO.getUserById(teacherId);
            if (teacher != null) {
                boolean deptMatches = group.getDepartment() == null || group.getDepartment().isEmpty() 
                        || group.getDepartment().equals(teacher.getDepartment())
                        || group.getDepartment().equals(teacher.getDepartmentName())
                        || (group.getDepartmentName() != null && group.getDepartmentName().equals(teacher.getDepartmentName()));
                if (deptMatches) {
                    groupDAO.assignTeacherToGroup(groupId, teacherId, currentUser.getId());
                }
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/groups?action=detail&groupId=" + groupId + "&success=teacherAssigned");
    }

    private void handleUnassignTeacher(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws IOException {
        String groupId = request.getParameter("groupId");
        if (!verifyGroupOwnership(groupId, currentUser)) {
            response.sendRedirect(request.getContextPath() + "/admin/groups?error=unauthorized");
            return;
        }
        String teacherId = request.getParameter("teacherId");
        if (teacherId != null) {
            groupDAO.unassignTeacherFromGroup(groupId, teacherId);
        }
        response.sendRedirect(request.getContextPath() + "/admin/groups?action=detail&groupId=" + groupId + "&success=teacherUnassigned");
    }

    private void handleArchive(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws IOException {
        String groupId = request.getParameter("groupId");
        if (!verifyGroupOwnership(groupId, currentUser)) {
            response.sendRedirect(request.getContextPath() + "/admin/groups?error=unauthorized");
            return;
        }
        groupDAO.archiveGroup(groupId);
        response.sendRedirect(request.getContextPath() + "/admin/groups?success=archived");
    }

    private void handleUnarchive(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws IOException {
        String groupId = request.getParameter("groupId");
        if (!verifyGroupOwnership(groupId, currentUser)) {
            response.sendRedirect(request.getContextPath() + "/admin/groups?error=unauthorized");
            return;
        }
        groupDAO.unarchiveGroup(groupId);
        response.sendRedirect(request.getContextPath() + "/admin/groups?success=unarchived");
    }

    private void handleDelete(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws IOException {
        String groupId = request.getParameter("groupId");
        if (!verifyGroupOwnership(groupId, currentUser)) {
            response.sendRedirect(request.getContextPath() + "/admin/groups?error=unauthorized");
            return;
        }
        groupDAO.deleteGroup(groupId);
        response.sendRedirect(request.getContextPath() + "/admin/groups?success=deleted");
    }
}
