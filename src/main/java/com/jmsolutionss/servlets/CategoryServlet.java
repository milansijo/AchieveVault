package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.AchievementDAO;
import com.jmsolutionss.dao.IAchievementDAO;
import com.jmsolutionss.dao.CategoryDAO;
import com.jmsolutionss.dao.ICategoryDAO;
import com.jmsolutionss.models.Achievement;
import com.jmsolutionss.models.Category;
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

@WebServlet("/categories")
public class CategoryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient ICategoryDAO categoryDAO;
    private transient IAchievementDAO achievementDAO;

    public void init() {
        categoryDAO = new CategoryDAO();
        achievementDAO = new AchievementDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }

        try {
            switch (action) {
                case "view":
                    viewCategory(request, response);
                    break;
                case "viewAll":
                    viewAllCertifications(request, response);
                    break;
                case "list":
                default:
                    listCategories(request, response);
                    break;
            }
        } catch (Exception ex) {
            throw new ServletException(ex);
        }
    }

    private void listCategories(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (User) session.getAttribute("user");

        List<Category> list = categoryDAO.getCategoriesForInstitution(user.getInstitution());

        // Get achievement counts per category for this user
        Map<String, Long> categoryCounts = achievementDAO.getCategoryCountsByUserId(user.getId());
        request.setAttribute("categoryCounts", categoryCounts);

        long total = 0;
        for (Long count : categoryCounts.values()) {
            total += count;
        }
        request.setAttribute("totalCertifications", total);

        request.setAttribute("categories", list);
        request.getRequestDispatcher("/categories.jsp").forward(request, response);
    }

    private void viewCategory(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (User) session.getAttribute("user");

        String categoryId = request.getParameter("id");
        if (categoryId == null || categoryId.isEmpty()) {
            response.sendRedirect("categories");
            return;
        }

        Category category = categoryDAO.getCategoryById(categoryId);
        if (category == null) {
            response.sendRedirect("categories");
            return;
        }

        List<Achievement> achievements = achievementDAO.getAchievementsByUserIdAndCategory(user.getId(), categoryId);

        request.setAttribute("category", category);
        request.setAttribute("achievements", achievements);
        request.getRequestDispatcher("/category_achievements.jsp").forward(request, response);
    }

    private void viewAllCertifications(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (User) session.getAttribute("user");

        // Create a mock category for "All Certifications"
        Category allCategory = new Category();
        allCategory.setId("all");
        allCategory.setName("All Certifications");
        allCategory.setIcon("bi-collection");
        allCategory.setType("overview");

        List<Achievement> achievements = achievementDAO.getAchievementsByUserId(user.getId());

        request.setAttribute("category", allCategory);
        request.setAttribute("achievements", achievements);
        request.getRequestDispatcher("/category_achievements.jsp").forward(request, response);
    }
}
