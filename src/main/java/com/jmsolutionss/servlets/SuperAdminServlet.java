package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.*;
import com.jmsolutionss.models.InstitutionMetrics;
import com.jmsolutionss.models.StudentGroup;
import com.jmsolutionss.models.User;

import java.io.IOException;
import java.util.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/superadmin/dashboard")
public class SuperAdminServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IUserDAO userDAO;
    private transient IGroupDAO groupDAO;
    private transient IAchievementDAO achievementDAO;

    public void init() {
        userDAO = new UserDAO();
        groupDAO = new GroupDAO();
        achievementDAO = new AchievementDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Role guard: super_admin only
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

        // ========== PER-INSTITUTION METRICS ==========

        // 1. User counts per institution (students, teachers, admins)
        List<InstitutionMetrics> metricsList = userDAO.getInstitutionUserMetrics();

        // 2. Group counts per institution
        Map<String, Integer> groupCounts = ((GroupDAO) groupDAO).getGroupCountsByInstitution();

        // 3. Achievement counts per institution (pending, forwarded, approved)
        Map<String, int[]> achievementCounts = ((AchievementDAO) achievementDAO).getAchievementCountsByInstitution();

        // Merge group and achievement data into the metrics list
        // Fetch all institutions from the institutions table to ensure empty ones are shown
        // We use this as our single source of truth for valid institutions
        List<com.jmsolutionss.models.Institution> allSavedInstitutions = new InstitutionDAO().getAllInstitutions();
        Set<String> validInstitutionNames = new LinkedHashSet<>();
        
        for (com.jmsolutionss.models.Institution inst : allSavedInstitutions) {
            validInstitutionNames.add(inst.getName());
        }

        // Initialize metricsMap ONLY with valid institutions
        Map<String, InstitutionMetrics> metricsMap = new LinkedHashMap<>();
        for (String instName : validInstitutionNames) {
            metricsMap.put(instName, new InstitutionMetrics(instName));
        }

        // Merge in user metrics (only if institution is valid)
        for (InstitutionMetrics m : metricsList) {
            if (metricsMap.containsKey(m.getInstitutionName())) {
                InstitutionMetrics target = metricsMap.get(m.getInstitutionName());
                target.setStudentCount(m.getStudentCount());
                target.setTeacherCount(m.getTeacherCount());
                target.setAdminCount(m.getAdminCount());
            }
        }

        // Merge in group counts
        for (Map.Entry<String, Integer> entry : groupCounts.entrySet()) {
            if (metricsMap.containsKey(entry.getKey())) {
                metricsMap.get(entry.getKey()).setGroupCount(entry.getValue());
            }
        }

        // Merge in achievement counts
        for (Map.Entry<String, int[]> entry : achievementCounts.entrySet()) {
            if (metricsMap.containsKey(entry.getKey())) {
                InstitutionMetrics m = metricsMap.get(entry.getKey());
                int[] counts = entry.getValue();
                m.setPendingAchievements(counts[0]);
                m.setForwardedAchievements(counts[1]);
                m.setApprovedAchievements(counts[2]);
            }
        }

        List<InstitutionMetrics> finalMetrics = new ArrayList<>(metricsMap.values());

        // Compute totals
        int totalStudents = 0, totalTeachers = 0, totalAdmins = 0, totalGroups = 0;
        for (InstitutionMetrics m : finalMetrics) {
            totalStudents += m.getStudentCount();
            totalTeachers += m.getTeacherCount();
            totalAdmins += m.getAdminCount();
            totalGroups += m.getGroupCount();
        }

        request.setAttribute("institutionMetrics", finalMetrics);
        request.setAttribute("institutionCount", finalMetrics.size());
        request.setAttribute("totalStudents", totalStudents);
        request.setAttribute("totalTeachers", totalTeachers);
        request.setAttribute("totalAdmins", totalAdmins);
        request.setAttribute("totalGroups", totalGroups);

        request.getRequestDispatcher("/superadmin_dashboard.jsp").forward(request, response);
    }
}
