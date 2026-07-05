package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.AchievementDAO;
import com.jmsolutionss.dao.IAchievementDAO;
import com.jmsolutionss.dao.IUserDAO;
import com.jmsolutionss.dao.UserDAO;
import com.jmsolutionss.dao.IGroupDAO;
import com.jmsolutionss.dao.GroupDAO;
import com.jmsolutionss.models.Achievement;
import com.jmsolutionss.models.User;

import java.io.IOException;
import java.util.List;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/teacher/students")
public class TeacherServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IUserDAO userDAO;
    private transient IAchievementDAO achievementDAO;
    private transient IGroupDAO groupDAO;

    public void init() {
        userDAO = new UserDAO();
        achievementDAO = new AchievementDAO();
        groupDAO = new GroupDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User teacher = (User) session.getAttribute("user");
        String role = teacher.getRole();

        // Only teachers can access this
        if (role == null || !role.equals("teacher")) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied");
            return;
        }

        String action = request.getParameter("action");

        if ("viewProfile".equals(action)) {
            viewStudentProfile(request, response, teacher);
        } else {
            listStudents(request, response, teacher);
        }
    }

    private void listStudents(HttpServletRequest request, HttpServletResponse response, User teacher)
            throws ServletException, IOException {

        // Only show students who are in groups assigned to this teacher
        List<User> students = groupDAO.getStudentsByTeacherId(teacher.getId());

        // Apply search filter
        String searchQuery = request.getParameter("search");
        if (searchQuery != null && !searchQuery.trim().isEmpty()) {
            String lowerSearch = searchQuery.trim().toLowerCase();
            students = students.stream()
                .filter(s -> (s.getName() != null && s.getName().toLowerCase().contains(lowerSearch)) || 
                             (s.getAdmissionNumber() != null && s.getAdmissionNumber().toLowerCase().contains(lowerSearch)))
                .collect(java.util.stream.Collectors.toList());
        }

        // Get achievement count for each student
        java.util.Map<String, Integer> achievementCounts = new java.util.HashMap<>();
        for (User student : students) {
            List<Achievement> achievements = achievementDAO.getAchievementsByUserId(student.getId());
            achievementCounts.put(student.getId(), achievements.size());
        }

        request.setAttribute("students", students);
        request.setAttribute("achievementCounts", achievementCounts);
        request.setAttribute("teacherInstitution", teacher.getInstitution());
        request.getRequestDispatcher("/teacher_students.jsp").forward(request, response);
    }

    private void viewStudentProfile(HttpServletRequest request, HttpServletResponse response, User teacher)
            throws ServletException, IOException {

        String studentId = request.getParameter("studentId");
        if (studentId == null || studentId.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/teacher/students");
            return;
        }

        User student = userDAO.getUserById(studentId);

        // Verify student exists and belongs to same institution
        if (student == null || !java.util.Objects.equals(student.getInstitution(), teacher.getInstitution())) {
            response.sendRedirect(request.getContextPath() + "/teacher/students?error=access");
            return;
        }

        // Verify student is in a group managed by this teacher
        boolean isManaged = false;
        List<User> managedStudents = groupDAO.getStudentsByTeacherId(teacher.getId());
        for (User u : managedStudents) {
            if (u.getId().equals(student.getId())) {
                isManaged = true;
                break;
            }
        }

        if (!isManaged) {
            response.sendRedirect(request.getContextPath() + "/teacher/students?error=unauthorized_group");
            return;
        }

        // Get student achievements
        List<Achievement> achievements = achievementDAO.getAchievementsByUserId(studentId);

        // Compute stats
        long totalAchievements = achievements.size();
        long academicCount = achievements.stream()
                .filter(a -> "academic".equalsIgnoreCase(a.getType())).count();
        long extracurricularCount = achievements.stream()
                .filter(a -> "extracurricular".equalsIgnoreCase(a.getType())).count();
        long professionalCount = achievements.stream()
                .filter(a -> "professional".equalsIgnoreCase(a.getType())).count();

        // Status counts
        long approvedCount = achievements.stream()
                .filter(a -> "approved".equalsIgnoreCase(a.getStatus()) || "verified".equalsIgnoreCase(a.getStatus()))
                .count();
        long pendingCount = achievements.stream()
                .filter(a -> "pending".equalsIgnoreCase(a.getStatus())).count();
        long rejectedCount = achievements.stream()
                .filter(a -> "rejected".equalsIgnoreCase(a.getStatus())).count();

        int totalActivityPoints = achievementDAO.getTotalActivityPointsByUserId(studentId);

        request.setAttribute("student", student);
        request.setAttribute("studentAchievements", achievements);
        request.setAttribute("totalAchievements", totalAchievements);
        request.setAttribute("academicCount", academicCount);
        request.setAttribute("extracurricularCount", extracurricularCount);
        request.setAttribute("professionalCount", professionalCount);
        request.setAttribute("approvedCount", approvedCount);
        request.setAttribute("pendingCount", pendingCount);
        request.setAttribute("rejectedCount", rejectedCount);
        request.setAttribute("totalActivityPoints", totalActivityPoints);

        request.getRequestDispatcher("/teacher_student_profile.jsp").forward(request, response);
    }
}
