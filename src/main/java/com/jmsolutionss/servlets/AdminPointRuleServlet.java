package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.*;
import com.jmsolutionss.models.ActivityPointRule;
import com.jmsolutionss.models.Category;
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

@WebServlet("/admin/point-rules")
public class AdminPointRuleServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IGroupDAO groupDAO;
    private transient ICategoryDAO categoryDAO;
    private transient IPointRuleDAO pointRuleDAO;

    public void init() {
        groupDAO = new GroupDAO();
        categoryDAO = new CategoryDAO();
        pointRuleDAO = new PointRuleDAO();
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

        // Institution is always the admin's own
        String institution = currentUser.getInstitution();
        if (institution == null || institution.isEmpty()) {
            request.setAttribute("error", "Your account has no institution assigned. Please contact the Super Admin.");
            request.getRequestDispatcher("/admin_point_rules.jsp").forward(request, response);
            return;
        }

        // Get all active groups for this institution
        List<StudentGroup> groups = groupDAO.getGroupsByInstitution(institution);
        groups.removeIf(StudentGroup::isArchived);

        List<Category> categories = categoryDAO.getCategoriesForInstitution(institution);

        // Determine selected group — from parameter or default to first
        String selectedGroupId = request.getParameter("groupId");
        if ((selectedGroupId == null || selectedGroupId.isEmpty()) && !groups.isEmpty()) {
            selectedGroupId = groups.get(0).getId();
        }

        // Verify selected group belongs to admin's institution
        StudentGroup selectedGroup = null;
        for (StudentGroup g : groups) {
            if (g.getId().equals(selectedGroupId)) {
                selectedGroup = g;
                break;
            }
        }

        // Build rule map for the selected group only
        Map<String, ActivityPointRule> ruleMap = new HashMap<>();
        if (selectedGroupId != null && selectedGroup != null) {
            List<ActivityPointRule> existingRules = pointRuleDAO.getAllRulesByInstitution(institution);
            for (ActivityPointRule rule : existingRules) {
                if (rule.getGroupId().equals(selectedGroupId)) {
                    ruleMap.put(rule.getCategoryId(), rule);
                }
            }
        }

        request.setAttribute("groups", groups);
        request.setAttribute("categories", categories);
        request.setAttribute("ruleMap", ruleMap);
        request.setAttribute("selectedGroupId", selectedGroupId);
        request.setAttribute("selectedGroup", selectedGroup);

        request.getRequestDispatcher("/admin_point_rules.jsp").forward(request, response);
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

        String groupId = request.getParameter("groupId");
        if (groupId == null || groupId.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/point-rules?error=nogroup");
            return;
        }

        // Verify group belongs to admin's institution
        StudentGroup group = groupDAO.getGroupById(groupId);
        if (group == null || !group.getInstitution().equals(currentUser.getInstitution())) {
            response.sendRedirect(request.getContextPath() + "/admin/point-rules?error=unauthorized");
            return;
        }

        List<Category> categories = categoryDAO.getCategoriesForInstitution(currentUser.getInstitution());
        List<ActivityPointRule> rulesToSave = new ArrayList<>();

        for (Category cat : categories) {
            String paramName = "points_" + cat.getId();
            String valueStr = request.getParameter(paramName);
            if (valueStr != null && !valueStr.trim().isEmpty()) {
                try {
                    int pointValue = Integer.parseInt(valueStr.trim());
                    if (pointValue >= 0) {
                        ActivityPointRule rule = new ActivityPointRule();
                        rule.setGroupId(groupId);
                        rule.setCategoryId(cat.getId());
                        rule.setPointValue(pointValue);
                        rule.setUpdatedBy(currentUser.getId());
                        
                        // Handle prize points - fallback to standard pointValue if not set
                        String firstStr = request.getParameter("points_first_" + cat.getId());
                        if (firstStr != null && !firstStr.trim().isEmpty()) {
                            try { rule.setFirstPrizePoints(Integer.parseInt(firstStr.trim())); } catch (NumberFormatException e) { rule.setFirstPrizePoints(pointValue); }
                        } else {
                            rule.setFirstPrizePoints(pointValue);
                        }
                        
                        String secondStr = request.getParameter("points_second_" + cat.getId());
                        if (secondStr != null && !secondStr.trim().isEmpty()) {
                            try { rule.setSecondPrizePoints(Integer.parseInt(secondStr.trim())); } catch (NumberFormatException e) { rule.setSecondPrizePoints(pointValue); }
                        } else {
                            rule.setSecondPrizePoints(pointValue);
                        }
                        
                        String thirdStr = request.getParameter("points_third_" + cat.getId());
                        if (thirdStr != null && !thirdStr.trim().isEmpty()) {
                            try { rule.setThirdPrizePoints(Integer.parseInt(thirdStr.trim())); } catch (NumberFormatException e) { rule.setThirdPrizePoints(pointValue); }
                        } else {
                            rule.setThirdPrizePoints(pointValue);
                        }

                        rulesToSave.add(rule);
                    }
                } catch (NumberFormatException ignored) {}
            }
        }

        if (!rulesToSave.isEmpty()) {
            pointRuleDAO.batchSaveRules(rulesToSave);
        }

        response.sendRedirect(request.getContextPath() + "/admin/point-rules?groupId=" + groupId + "&success=saved");
    }
}
