package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.AchievementDAO;
import com.jmsolutionss.dao.IAchievementDAO;
import com.jmsolutionss.models.Achievement;
import com.jmsolutionss.models.User;
import com.jmsolutionss.dao.INotificationDAO;
import com.jmsolutionss.dao.NotificationDAO;
import com.jmsolutionss.models.Notification;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.StringJoiner;
import java.util.stream.Collectors;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private transient IAchievementDAO achievementDAO;
    private transient INotificationDAO notificationDAO;

    public void init() {
        achievementDAO = new AchievementDAO();
        notificationDAO = new NotificationDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");
        String userId = user.getId();
        String role = user.getRole();
        if ("super_admin".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/superadmin/dashboard");
            return;
        }
        request.setAttribute("userRole", role);

        // ===== TEACHER / ACADEMIC ADMIN DASHBOARD =====
        if ("teacher".equals(role) || "academic_admin".equals(role)) {
            com.jmsolutionss.dao.UserDAO userDAO = new com.jmsolutionss.dao.UserDAO();
            com.jmsolutionss.dao.GroupDAO groupDAO = new com.jmsolutionss.dao.GroupDAO();
            String institution = user.getInstitution();

            if ("academic_admin".equals(role)) {
                List<Achievement> forwarded = achievementDAO.getAchievementsByStatusAndInstitution("forwarded", institution);
                List<Achievement> approved = achievementDAO.getAchievementsByStatusAndInstitution("approved", institution);

                request.setAttribute("forwardedCount", forwarded.size());
                request.setAttribute("approvedCount", approved.size());

                List<User> institutionStudents = userDAO.getStudentsByInstitution(institution);
                request.setAttribute("totalStudents", institutionStudents.size());

                List<com.jmsolutionss.models.StudentGroup> groups = groupDAO.getGroupsByInstitution(institution);
                request.setAttribute("groupCount", groups.size());

                Map<String, Long> deptBreakdown = institutionStudents.stream()
                        .filter(s -> s.getDepartmentName() != null && !s.getDepartmentName().trim().isEmpty())
                        .collect(Collectors.groupingBy(User::getDepartmentName, Collectors.counting()));
                request.setAttribute("departmentBreakdown", deptBreakdown);

                List<Achievement> recentItems = forwarded.stream().limit(5).collect(Collectors.toList());
                request.setAttribute("recentAchievements", recentItems);
            } else {
                List<com.jmsolutionss.models.StudentGroup> assignedGroups = groupDAO.getGroupsByTeacherId(userId);
                request.setAttribute("assignedGroupsCount", assignedGroups.size());

                List<User> myStudents = groupDAO.getStudentsByTeacherId(userId);
                request.setAttribute("totalStudents", myStudents.size());

                List<Achievement> pending = achievementDAO.getAchievementsByStatusAndInstitution("pending", institution);
                List<String> myStudentIds = myStudents.stream().map(User::getId).collect(Collectors.toList());
                List<Achievement> myPending = pending.stream()
                        .filter(a -> myStudentIds.contains(a.getUserId()))
                        .collect(Collectors.toList());

                request.setAttribute("pendingCount", myPending.size());
                List<Achievement> recentItems = myPending.stream().limit(5).collect(Collectors.toList());
                request.setAttribute("recentAchievements", recentItems);
            }

            request.getRequestDispatcher("/dashboard.jsp").forward(request, response);
            return;
        }

        // ===== STUDENT DASHBOARD =====
        LocalDate now = LocalDate.now();
        int currentYear = now.getYear();
        int currentMonth = now.getMonthValue();
        int prevMonth = currentMonth == 1 ? 12 : currentMonth - 1;
        int prevYear = currentMonth == 1 ? currentYear - 1 : currentYear;

        // --- Metric Cards with real data ---
        List<Achievement> achievements = achievementDAO.getAchievementsByUserId(userId);
        int totalAchievements = achievements.size();

        long approvedCount = achievements.stream().filter(a -> "approved".equals(a.getStatus()) || "verified".equals(a.getStatus())).count();
        long pendingCount = achievements.stream().filter(a -> "pending".equals(a.getStatus())).count();

        // Month-over-month change
        int thisMonthCount = achievementDAO.getCountForMonth(userId, currentYear, currentMonth);
        int lastMonthCount = achievementDAO.getCountForMonth(userId, prevYear, prevMonth);
        int monthChange = thisMonthCount - lastMonthCount;

        // --- Monthly Bar Chart data (real) ---
        Map<Integer, int[]> monthlyData = achievementDAO.getMonthlyCountsByType(userId, currentYear);
        StringJoiner academicArr = new StringJoiner(",", "[", "]");
        StringJoiner extracurricularArr = new StringJoiner(",", "[", "]");
        for (int m = 1; m <= 12; m++) {
            int[] counts = monthlyData.getOrDefault(m, new int[]{0, 0});
            academicArr.add(String.valueOf(counts[0]));
            extracurricularArr.add(String.valueOf(counts[1]));
        }

        // --- Category Donut Chart data (real) ---
        Map<String, Long> categoryCounts = achievementDAO.getCategoryCountsByUserId(userId);
        StringJoiner catLabels = new StringJoiner(",", "[", "]");
        StringJoiner catData = new StringJoiner(",", "[", "]");
        for (Map.Entry<String, Long> entry : categoryCounts.entrySet()) {
            catLabels.add(com.jmsolutionss.utils.ServletUtils.jsString(entry.getKey()));
            catData.add(String.valueOf(entry.getValue()));
        }

        // --- Recent Achievements (top 5) ---
        List<Achievement> recent = achievements.stream().limit(5).collect(Collectors.toList());

        // --- Highlights (exclude rejected achievements; prefer approved/verified first) ---
        List<Achievement> highlights = achievements.stream()
                .filter(a -> !"rejected".equalsIgnoreCase(a.getStatus()))
                .sorted((a, b) -> {
                    boolean aApp = "approved".equalsIgnoreCase(a.getStatus()) || "verified".equalsIgnoreCase(a.getStatus());
                    boolean bApp = "approved".equalsIgnoreCase(b.getStatus()) || "verified".equalsIgnoreCase(b.getStatus());
                    if (aApp == bApp) return 0;
                    return aApp ? -1 : 1;
                })
                .limit(2)
                .collect(Collectors.toList());

        // Total Activity Points
        int totalActivityPoints = achievementDAO.getTotalActivityPointsByUserId(userId);

        // --- Notifications ---
        List<Notification> unreadNotifications = notificationDAO.getUnreadNotificationsForUser(userId);
        request.setAttribute("unreadNotifications", unreadNotifications);

        // Pass all to JSP
        request.setAttribute("totalAchievements", totalAchievements);
        request.setAttribute("approvedCount", approvedCount);
        request.setAttribute("pendingCount", pendingCount);
        request.setAttribute("totalActivityPoints", totalActivityPoints);
        request.setAttribute("thisMonthCount", thisMonthCount);
        request.setAttribute("monthChange", monthChange);
        request.setAttribute("recentAchievements", recent);
        request.setAttribute("highlightAchievements", highlights);

        // Chart data as JSON-ready strings
        request.setAttribute("monthlyAcademic", academicArr.toString());
        request.setAttribute("monthlyExtracurricular", extracurricularArr.toString());
        request.setAttribute("categoryLabels", catLabels.toString());
        request.setAttribute("categoryData", catData.toString());

        request.getRequestDispatcher("/dashboard.jsp").forward(request, response);
    }
}
