package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.AchievementDAO;
import com.jmsolutionss.dao.CategoryDAO;
import com.jmsolutionss.dao.IAchievementDAO;
import com.jmsolutionss.dao.ICategoryDAO;
import com.jmsolutionss.models.Achievement;
import com.jmsolutionss.models.User;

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

@WebServlet("/analytics")
public class AnalyticsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IAchievementDAO achievementDAO;
    private transient ICategoryDAO categoryDAO;

    public void init() {
        achievementDAO = new AchievementDAO();
        categoryDAO = new CategoryDAO();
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
        int currentYear = LocalDate.now().getYear();

        List<Achievement> achievements = achievementDAO.getAchievementsByUserId(userId);

        // --- Type counts ---
        long academicCount = achievements.stream().filter(a -> "academic".equalsIgnoreCase(a.getType())).count();
        long extracurricularCount = achievements.stream().filter(a -> "extracurricular".equalsIgnoreCase(a.getType())).count();
        long professionalCount = achievements.stream().filter(a -> "professional".equalsIgnoreCase(a.getType())).count();

        // --- Status counts from DB ---
        Map<String, Long> statusCounts = achievementDAO.getStatusCountsByUserId(userId);
        long verifiedCount = statusCounts.getOrDefault("verified", 0L);
        long pendingCount = statusCounts.getOrDefault("pending", 0L);
        long rejectedCount = statusCounts.getOrDefault("rejected", 0L);

        // --- Monthly Trend Line Chart (real data) ---
        Map<Integer, int[]> monthlyData = achievementDAO.getMonthlyCountsByType(userId, currentYear);
        StringJoiner monthlyTrend = new StringJoiner(",", "[", "]");
        for (int m = 1; m <= 12; m++) {
            int[] counts = monthlyData.get(m);
            int total = counts[0] + counts[1] + counts[2]; // sum all types
            monthlyTrend.add(String.valueOf(total));
        }

        // --- Category Breakdown Bar Chart (real data from DB) ---
        Map<String, Long> categoryCounts = achievementDAO.getCategoryCountsByUserId(userId);
        StringJoiner catLabels = new StringJoiner(",", "[", "]");
        StringJoiner catData = new StringJoiner(",", "[", "]");
        for (Map.Entry<String, Long> entry : categoryCounts.entrySet()) {
            catLabels.add(com.jmsolutionss.utils.ServletUtils.jsString(entry.getKey()));
            catData.add(String.valueOf(entry.getValue()));
        }

        // --- Top Highlighted Achievements ---
        List<Achievement> topAchievements = achievements.stream()
                .filter(Achievement::isHighlighted)
                .limit(5)
                .collect(Collectors.toList());
        if (topAchievements.isEmpty()) {
            topAchievements = achievements.stream().limit(5).collect(Collectors.toList());
        }

        // Pass to JSP
        request.setAttribute("totalAchievements", achievements.size());
        request.setAttribute("academicCount", academicCount);
        request.setAttribute("extracurricularCount", extracurricularCount);
        request.setAttribute("professionalCount", professionalCount);
        request.setAttribute("verifiedCount", verifiedCount);
        request.setAttribute("pendingCount", pendingCount);
        request.setAttribute("rejectedCount", rejectedCount);
        request.setAttribute("topAchievements", topAchievements);

        // Chart data as JSON-ready strings
        request.setAttribute("monthlyTrend", monthlyTrend.toString());
        request.setAttribute("catLabels", catLabels.toString());
        request.setAttribute("catData", catData.toString());

        request.getRequestDispatcher("/analytics.jsp").forward(request, response);
    }
}
