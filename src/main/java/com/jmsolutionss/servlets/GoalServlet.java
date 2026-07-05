package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.CategoryDAO;
import com.jmsolutionss.dao.GoalDAO;
import com.jmsolutionss.dao.ICategoryDAO;
import com.jmsolutionss.dao.IGoalDAO;
import com.jmsolutionss.models.Category;
import com.jmsolutionss.models.Goal;
import com.jmsolutionss.models.User;

import java.io.IOException;
import java.sql.Date;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/goals")
public class GoalServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IGoalDAO goalDAO;
    private transient ICategoryDAO categoryDAO;

    public void init() {
        goalDAO = new GoalDAO();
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
        String action = request.getParameter("action");

        if (action == null) {
            action = "list";
        }

        try {
            switch (action) {
                case "add":
                    showAddForm(request, response, user);
                    break;
                case "edit":
                    showEditForm(request, response, user);
                    break;
                case "delete":
                    deleteGoal(request, response);
                    break;
                case "complete":
                    markGoalComplete(request, response, user.getId());
                    break;
                default:
                    listGoals(request, response, user.getId());
                    break;
            }
        } catch (Exception ex) {
            throw new ServletException(ex);
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");
        String action = request.getParameter("action");

        if ("insert".equals(action)) {
            insertGoal(request, response, user.getId());
        } else if ("update".equals(action)) {
            updateGoal(request, response, user.getId());
        } else if ("updateProgress".equals(action)) {
            updateProgress(request, response, user.getId());
        } else {
            response.sendRedirect("goals");
        }
    }

    private void listGoals(HttpServletRequest request, HttpServletResponse response, String userId)
            throws ServletException, IOException {
        List<Goal> list = goalDAO.getGoalsByUserId(userId);
        request.setAttribute("goals", list);
        request.getRequestDispatcher("/goals.jsp").forward(request, response);
    }

    private void showAddForm(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        List<Category> categories = categoryDAO.getCategoriesForInstitution(user.getInstitution());
        request.setAttribute("categories", categories);
        request.getRequestDispatcher("/add_goal.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        String id = request.getParameter("id");
        Goal existingGoal = goalDAO.getGoalById(id);

        if (existingGoal != null && existingGoal.getUserId().equals(user.getId())) {
            List<Category> categories = categoryDAO.getCategoriesForInstitution(user.getInstitution());
            request.setAttribute("goal", existingGoal);
            request.setAttribute("categories", categories);
            request.getRequestDispatcher("/edit_goal.jsp").forward(request, response);
        } else {
            response.sendRedirect("goals");
        }
    }

    private void insertGoal(HttpServletRequest request, HttpServletResponse response, String userId)
            throws IOException {
        String name = request.getParameter("name");
        String targetMilestone = request.getParameter("targetMilestone");
        String categoryId = request.getParameter("categoryId");
        String dateStr = request.getParameter("targetDate");

        Date targetDate;
        try {
            targetDate = (dateStr != null && !dateStr.isEmpty()) ? Date.valueOf(dateStr) 
                    : new Date(System.currentTimeMillis() + 90L * 24 * 60 * 60 * 1000);
        } catch (IllegalArgumentException e) {
            targetDate = new Date(System.currentTimeMillis() + 90L * 24 * 60 * 60 * 1000);
        }

        Goal newGoal = new Goal();
        newGoal.setUserId(userId);
        newGoal.setName(name);
        newGoal.setTargetMilestone(targetMilestone);
        newGoal.setCategoryId(categoryId);
        newGoal.setTargetDate(targetDate);
        newGoal.setCurrentProgress(0); // Starts at 0
        newGoal.setCompleted(false);

        goalDAO.addGoal(newGoal);
        response.sendRedirect("goals");
    }

    private void updateGoal(HttpServletRequest request, HttpServletResponse response, String userId)
            throws IOException {
        String id = request.getParameter("id");

        // Fetch existing first to retain some fields
        Goal existingGoal = goalDAO.getGoalById(id);
        if (existingGoal != null && existingGoal.getUserId().equals(userId)) {
            String name = request.getParameter("name");
            String targetMilestone = request.getParameter("targetMilestone");
            String categoryId = request.getParameter("categoryId");
            String dateStr = request.getParameter("targetDate");

            Date targetDate;
            try {
                targetDate = (dateStr != null && !dateStr.isEmpty()) ? Date.valueOf(dateStr) : existingGoal.getTargetDate();
            } catch (IllegalArgumentException e) {
                targetDate = existingGoal.getTargetDate();
            }

            existingGoal.setName(name);
            existingGoal.setTargetMilestone(targetMilestone);
            existingGoal.setCategoryId(categoryId);
            existingGoal.setTargetDate(targetDate);

            goalDAO.updateGoal(existingGoal);
        }

        response.sendRedirect("goals");
    }

    private void updateProgress(HttpServletRequest request, HttpServletResponse response, String userId)
            throws IOException {
        String id = request.getParameter("id");
        int progress = 0;
        try {
            String progressStr = request.getParameter("currentProgress");
            if (progressStr != null && !progressStr.isEmpty()) {
                progress = Integer.parseInt(progressStr);
            }
        } catch (NumberFormatException e) {
            response.sendRedirect("goals?error=invalid_progress");
            return;
        }

        Goal existingGoal = goalDAO.getGoalById(id);
        if (existingGoal != null && existingGoal.getUserId().equals(userId)) {
            existingGoal.setCurrentProgress(progress);
            if (progress >= 100) {
                existingGoal.setCompleted(true);
            }
            goalDAO.updateGoal(existingGoal);
        }

        response.sendRedirect("goals");
    }

    private void markGoalComplete(HttpServletRequest request, HttpServletResponse response, String userId)
            throws IOException {
        String id = request.getParameter("id");
        Goal existingGoal = goalDAO.getGoalById(id);

        if (existingGoal != null && existingGoal.getUserId().equals(userId)) {
            existingGoal.setCompleted(true);
            existingGoal.setCurrentProgress(100);
            goalDAO.updateGoal(existingGoal);
        }

        response.sendRedirect("goals");
    }

    private void deleteGoal(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String id = request.getParameter("id");
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            User user = (User) session.getAttribute("user");
            Goal existing = goalDAO.getGoalById(id);
            if (existing != null && existing.getUserId().equals(user.getId())) {
                goalDAO.deleteGoal(id);
            }
        }
        response.sendRedirect("goals");
    }
}
