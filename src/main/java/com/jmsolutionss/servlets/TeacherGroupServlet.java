package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.*;
import com.jmsolutionss.models.Course;
import com.jmsolutionss.models.Department;
import com.jmsolutionss.models.StudentGroup;
import com.jmsolutionss.models.User;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/teacher/groups")
public class TeacherGroupServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IGroupDAO groupDAO;
    private transient IUserDAO userDAO;
    private transient ICourseDAO courseDAO;
    private transient IDepartmentDAO departmentDAO;
    private transient IInstitutionDAO institutionDAO;

    public void init() {
        groupDAO = new GroupDAO();
        userDAO = new UserDAO();
        courseDAO = new CourseDAO();
        departmentDAO = new DepartmentDAO();
        institutionDAO = new InstitutionDAO();
    }

    /**
     * Resolve the human-readable department name from the department ID.
     * The user's department field stores the numeric ID (e.g. "2").
     * This method looks it up in the departments table to get the name (e.g. "BCA").
     */
    private String resolveDepartmentName(User teacher) {
        String dept = teacher.getDepartment();
        if (dept == null || dept.isEmpty()) return "";

        // First try the departmentName already on the user (set by SQL JOIN at login)
        String deptName = teacher.getDepartmentName();
        // If departmentName is already a real name (not equal to the numeric ID), use it
        if (deptName != null && !deptName.isEmpty() && !deptName.equals(dept)) {
            return deptName;
        }

        // Otherwise, do an explicit lookup by ID
        try {
            int deptId = Integer.parseInt(dept);
            Department d = departmentDAO.getDepartmentById(deptId);
            if (d != null) {
                teacher.setDepartmentName(d.getName()); // cache for session
                return d.getName();
            }
        } catch (NumberFormatException ignored) {}

        return dept; // last resort: return the raw value
    }

    // ======================== GET ========================

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        User teacher = (User) session.getAttribute("user");
        if (!"teacher".equals(teacher.getRole())) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String action = request.getParameter("action");

        if ("detail".equals(action)) {
            showGroupDetail(request, response, teacher);
        } else {
            listGroups(request, response, teacher);
        }
    }

    private void listGroups(HttpServletRequest request, HttpServletResponse response, User teacher)
            throws ServletException, IOException {

        String institution = teacher.getInstitution();
        String department = teacher.getDepartment();

        // Only show groups this teacher is assigned to (includes groups they created,
        // since the creator is auto-assigned on creation)
        List<StudentGroup> allGroups = groupDAO.getGroupsByTeacherId(teacher.getId());

        String departmentName = resolveDepartmentName(teacher);

        // Get courses for the create-group modal (only for teacher's department)
        List<Course> courses = courseDAO.getCoursesByInstitutionAndDepartment(institution, department);
        
        // If courses were saved under the department NAME instead of ID, try that too
        if (courses == null || courses.isEmpty()) {
            courses = courseDAO.getCoursesByInstitutionAndDepartment(institution, departmentName);
        }

        // Count unassigned students in teacher's department
        int unassignedCount = groupDAO.getUnassignedStudentsByDepartment(institution, department).size();

        request.setAttribute("groups", allGroups);
        request.setAttribute("courses", courses);
        request.setAttribute("unassignedCount", unassignedCount);
        request.setAttribute("teacherDepartment", departmentName);
        request.setAttribute("teacherInstitution", institution);
        request.setAttribute("showList", true);
        request.getRequestDispatcher("/teacher_groups.jsp").forward(request, response);
    }

    private void showGroupDetail(HttpServletRequest request, HttpServletResponse response, User teacher)
            throws ServletException, IOException {
        String groupId = request.getParameter("groupId");
        if (groupId == null || groupId.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/teacher/groups");
            return;
        }

        StudentGroup group = groupDAO.getGroupById(groupId);

        if (group == null || !group.getInstitution().equals(teacher.getInstitution())) {
            response.sendRedirect(request.getContextPath() + "/teacher/groups?error=access");
            return;
        }

        // Check teacher has access: is assigned to this group OR same department
        List<User> assignedTeachers = groupDAO.getTeachersByGroupId(groupId);
        boolean isAssigned = false;
        for (User t : assignedTeachers) {
            if (t.getId().equals(teacher.getId())) {
                isAssigned = true;
                break;
            }
        }
        boolean sameDept = isSameDepartment(group.getDepartment(), group.getDepartmentName(),
                teacher.getDepartment(), teacher.getDepartmentName());
        if (!isAssigned && !sameDept) {
            response.sendRedirect(request.getContextPath() + "/teacher/groups?error=access");
            return;
        }

        // Group members
        List<User> members = groupDAO.getStudentsByGroupId(groupId);

        // Unassigned students from teacher's department
        List<User> unassigned = groupDAO.getUnassignedStudentsByDepartment(
                teacher.getInstitution(), teacher.getDepartment());

        // Available teachers from same department (not yet assigned to this group)
        List<User> allDeptTeachers = userDAO.getUsersByRoleInstitutionAndDepartment(
                "teacher", teacher.getInstitution(), teacher.getDepartment());
        allDeptTeachers.removeIf(t -> assignedTeachers.stream().anyMatch(at -> at.getId().equals(t.getId())));

        request.setAttribute("group", group);
        request.setAttribute("members", members);
        request.setAttribute("unassigned", unassigned);
        request.setAttribute("assignedTeachers", assignedTeachers);
        request.setAttribute("availableTeachers", allDeptTeachers);
        request.setAttribute("currentTeacherId", teacher.getId());

        request.getRequestDispatcher("/teacher_group_detail.jsp").forward(request, response);
    }

    // ======================== POST ========================

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        User teacher = (User) session.getAttribute("user");
        if (!"teacher".equals(teacher.getRole())) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String action = request.getParameter("action");

        if ("createGroup".equals(action)) {
            handleCreateGroup(request, response, teacher);
        } else if ("updateGroup".equals(action)) {
            handleUpdateGroup(request, response, teacher);
        } else if ("addStudents".equals(action)) {
            handleAddStudents(request, response, teacher);
        } else if ("removeStudent".equals(action)) {
            handleRemoveStudent(request, response, teacher);
        } else if ("assignTeacher".equals(action)) {
            handleAssignTeacher(request, response, teacher);
        } else if ("unassignTeacher".equals(action)) {
            handleUnassignTeacher(request, response, teacher);
        } else if ("delete".equals(action)) {
            handleDelete(request, response, teacher);
        } else {
            response.sendRedirect(request.getContextPath() + "/teacher/groups");
        }
    }

    // ---------- Group Creation ----------
    private void handleCreateGroup(HttpServletRequest request, HttpServletResponse response, User teacher)
            throws IOException {
        String groupName = request.getParameter("groupName");
        String course = request.getParameter("course");
        String startYear = request.getParameter("startYear");
        String endYear = request.getParameter("endYear");
        String description = request.getParameter("description");

        if (groupName == null || groupName.trim().isEmpty() || course == null || course.isEmpty() || startYear == null || endYear == null) {
            response.sendRedirect(request.getContextPath() + "/teacher/groups?error=missingFields");
            return;
        }

        String academicYear = startYear + "-" + endYear;

        StudentGroup group = new StudentGroup();
        group.setGroupName(groupName.trim());
        group.setCourse(course);
        group.setAcademicYear(academicYear);
        group.setDescription(description);
        group.setInstitution(teacher.getInstitution());
        group.setDepartment(teacher.getDepartment());
        group.setCreatedBy(teacher.getId());

        boolean created = groupDAO.createGroup(group);
        if (created) {
            // Auto-assign the creator teacher to this group
            groupDAO.assignTeacherToGroup(group.getId(), teacher.getId(), teacher.getId());
            response.sendRedirect(request.getContextPath() + "/teacher/groups?success=created");
        } else {
            response.sendRedirect(request.getContextPath() + "/teacher/groups?error=createFailed");
        }
    }

    // ---------- Group Update ----------
    private void handleUpdateGroup(HttpServletRequest request, HttpServletResponse response, User teacher)
            throws IOException {
        String groupId = request.getParameter("groupId");
        if (!verifyAccess(groupId, teacher)) {
            response.sendRedirect(request.getContextPath() + "/teacher/groups?error=access");
            return;
        }

        StudentGroup group = groupDAO.getGroupById(groupId);
        if (group != null) {
            String groupName = request.getParameter("groupName");
            String description = request.getParameter("description");

            group.setGroupName(groupName != null ? groupName.trim() : group.getGroupName());
            group.setDescription(description);

            groupDAO.updateGroup(group);
            response.sendRedirect(request.getContextPath() + "/teacher/groups?success=updated");
        } else {
            response.sendRedirect(request.getContextPath() + "/teacher/groups?error=notfound");
        }
    }

    // ---------- Add Students (plural, with checkboxes) ----------
    private void handleAddStudents(HttpServletRequest request, HttpServletResponse response, User teacher)
            throws IOException {
        String groupId = request.getParameter("groupId");
        if (!verifyAccess(groupId, teacher)) {
            response.sendRedirect(request.getContextPath() + "/teacher/groups?error=access");
            return;
        }
        String[] studentIds = request.getParameterValues("studentIds");
        if (studentIds != null) {
            for (String sid : studentIds) {
                groupDAO.addStudentToGroup(groupId, sid);
            }
        }
        response.sendRedirect(request.getContextPath() + "/teacher/groups?action=detail&groupId=" + groupId + "&success=studentsAdded");
    }

    // ---------- Remove Student ----------
    private void handleRemoveStudent(HttpServletRequest request, HttpServletResponse response, User teacher)
            throws IOException {
        String groupId = request.getParameter("groupId");
        String userId = request.getParameter("userId");

        if (!verifyAccess(groupId, teacher)) {
            response.sendRedirect(request.getContextPath() + "/teacher/groups?error=access");
            return;
        }

        if (userId != null && !userId.isEmpty()) {
            groupDAO.removeStudentFromGroup(userId);
            response.sendRedirect(request.getContextPath() + "/teacher/groups?action=detail&groupId=" + groupId + "&success=studentRemoved");
        } else {
            response.sendRedirect(request.getContextPath() + "/teacher/groups?action=detail&groupId=" + groupId + "&error=missing_student");
        }
    }

    // ---------- Assign Teacher ----------
    private void handleAssignTeacher(HttpServletRequest request, HttpServletResponse response, User teacher)
            throws IOException {
        String groupId = request.getParameter("groupId");
        String teacherId = request.getParameter("teacherId");

        if (!verifyAccess(groupId, teacher)) {
            response.sendRedirect(request.getContextPath() + "/teacher/groups?error=access");
            return;
        }

        if (teacherId != null && !teacherId.isEmpty()) {
            User targetTeacher = userDAO.getUserById(teacherId);
            if (targetTeacher != null && "teacher".equals(targetTeacher.getRole())
                    && java.util.Objects.equals(teacher.getInstitution(), targetTeacher.getInstitution())
                    && isSameDepartment(teacher.getDepartment(), teacher.getDepartmentName(),
                            targetTeacher.getDepartment(), targetTeacher.getDepartmentName())) {
                groupDAO.assignTeacherToGroup(groupId, teacherId, teacher.getId());
                response.sendRedirect(request.getContextPath() + "/teacher/groups?action=detail&groupId=" + groupId + "&success=teacherAssigned");
            } else {
                response.sendRedirect(request.getContextPath() + "/teacher/groups?action=detail&groupId=" + groupId + "&error=invalid_teacher");
            }
        } else {
            response.sendRedirect(request.getContextPath() + "/teacher/groups?action=detail&groupId=" + groupId + "&error=missing_teacher");
        }
    }

    // ---------- Unassign Teacher ----------
    private void handleUnassignTeacher(HttpServletRequest request, HttpServletResponse response, User teacher)
            throws IOException {
        String groupId = request.getParameter("groupId");
        String teacherId = request.getParameter("teacherId");

        if (!verifyAccess(groupId, teacher)) {
            response.sendRedirect(request.getContextPath() + "/teacher/groups?error=access");
            return;
        }

        if (teacherId != null && !teacherId.isEmpty()) {
            groupDAO.unassignTeacherFromGroup(groupId, teacherId);
            response.sendRedirect(request.getContextPath() + "/teacher/groups?action=detail&groupId=" + groupId + "&success=teacherUnassigned");
        } else {
            response.sendRedirect(request.getContextPath() + "/teacher/groups?action=detail&groupId=" + groupId + "&error=missing_teacher");
        }
    }

    // ======================== HELPERS ========================

    private boolean isSameDepartment(String deptA, String deptNameA, String deptB, String deptNameB) {
        return (deptA != null && !deptA.isEmpty() && deptB != null && deptA.equalsIgnoreCase(deptB))
                || (deptNameA != null && !deptNameA.isEmpty() && deptNameB != null && deptNameA.equalsIgnoreCase(deptNameB))
                || (deptNameA != null && !deptNameA.isEmpty() && deptB != null && deptNameA.equalsIgnoreCase(deptB))
                || (deptA != null && !deptA.isEmpty() && deptNameB != null && deptA.equalsIgnoreCase(deptNameB));
    }

    private boolean verifyAccess(String groupId, User teacher) {
        if (groupId == null || groupId.isEmpty()) return false;
        StudentGroup group = groupDAO.getGroupById(groupId);
        if (group == null) return false;
        if (!group.getInstitution().equals(teacher.getInstitution())) return false;

        // Teacher must be assigned to this group to modify it
        List<User> assignedTeachers = groupDAO.getTeachersByGroupId(groupId);
        for (User t : assignedTeachers) {
            if (t.getId().equals(teacher.getId())) return true;
        }
        return false;
    }
    private void handleDelete(HttpServletRequest request, HttpServletResponse response, User teacher)
            throws IOException {
        String groupId = request.getParameter("groupId");
        if (!verifyAccess(groupId, teacher)) {
            response.sendRedirect(request.getContextPath() + "/teacher/groups?error=access");
            return;
        }
        groupDAO.deleteGroup(groupId);
        response.sendRedirect(request.getContextPath() + "/teacher/groups?success=deleted");
    }
}
