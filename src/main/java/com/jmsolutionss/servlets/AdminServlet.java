package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.AchievementDAO;
import com.jmsolutionss.dao.IAchievementDAO;
import com.jmsolutionss.dao.IPointRuleDAO;
import com.jmsolutionss.dao.IUserDAO;
import com.jmsolutionss.dao.PointRuleDAO;
import com.jmsolutionss.dao.UserDAO;
import com.jmsolutionss.models.Achievement;
import com.jmsolutionss.models.ActivityPointLog;
import com.jmsolutionss.models.User;
import com.jmsolutionss.dao.DepartmentDAO;
import com.jmsolutionss.dao.IDepartmentDAO;
import com.jmsolutionss.dao.InstitutionDAO;
import com.jmsolutionss.dao.IInstitutionDAO;
import com.jmsolutionss.dao.INotificationDAO;
import com.jmsolutionss.dao.NotificationDAO;
import com.jmsolutionss.dao.IGroupDAO;
import com.jmsolutionss.dao.GroupDAO;
import com.jmsolutionss.models.Institution;
import com.jmsolutionss.models.Department;
import com.jmsolutionss.models.Notification;
import java.io.IOException;
import java.sql.Timestamp;
import java.util.UUID;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/achievements")
public class AdminServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IAchievementDAO achievementDAO;
    private transient IPointRuleDAO pointRuleDAO;
    private transient IUserDAO userDAO;
    private transient IDepartmentDAO departmentDAO;
    private transient IInstitutionDAO institutionDAO;
    private transient INotificationDAO notificationDAO;
    private transient IGroupDAO groupDAO;

    public void init() {
        achievementDAO = new AchievementDAO();
        pointRuleDAO = new PointRuleDAO();
        userDAO = new UserDAO();
        departmentDAO = new DepartmentDAO();
        institutionDAO = new InstitutionDAO();
        notificationDAO = new NotificationDAO();
        groupDAO = new GroupDAO();
    }

    private String getInstitutionIdByName(String name) {
        if (name == null) return null;
        List<Institution> allInstitutions = institutionDAO.getAllInstitutions();
        for (Institution inst : allInstitutions) {
            if (name.equals(inst.getName())) {
                return inst.getId();
            }
        }
        return null;
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");
        String role = user.getRole();

        // Security check
        if (role == null || (!role.equals("teacher") && !role.equals("academic_admin"))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied");
            return;
        }

        List<Achievement> achievements;
        String institution = user.getInstitution();
        if (role.equals("teacher")) {
            achievements = achievementDAO.getAchievementsByStatusAndInstitution("pending", institution);

            // Filter: only show achievements from students in this teacher's assigned groups
            java.util.Set<String> managedStudentIds = new java.util.HashSet<>();
            List<User> managedStudents = groupDAO.getStudentsByTeacherId(user.getId());
            for (User ms : managedStudents) {
                managedStudentIds.add(ms.getId());
            }
            achievements = achievements.stream()
                .filter(a -> managedStudentIds.contains(a.getUserId()))
                .collect(java.util.stream.Collectors.toList());
        } else {
            // academic_admin sees forwarded ones from their institution
            achievements = achievementDAO.getAchievementsByStatusAndInstitution("forwarded", institution);
            
            // Load departments for the dashboard overview
            String institutionId = getInstitutionIdByName(institution);
            if (institutionId != null) {
                List<Department> departments = departmentDAO.getDepartmentsByInstitution(institutionId);
                request.setAttribute("dashboardDepartments", departments);
            }
            
            // Calculate suggested points for each forwarded achievement
            for (Achievement ach : achievements) {
                com.jmsolutionss.models.ActivityPointRule rule = pointRuleDAO.getRuleForStudentAchievement(ach.getUserId(), ach.getCategoryId());
                if (rule != null) {
                    ach.setHasPointRule(true);
                    int pts = rule.getPointValue();
                    String rank = ach.getPrizeRank();
                    if ("First Prize".equalsIgnoreCase(rank) && rule.getFirstPrizePoints() != null) pts = rule.getFirstPrizePoints();
                    else if ("Second Prize".equalsIgnoreCase(rank) && rule.getSecondPrizePoints() != null) pts = rule.getSecondPrizePoints();
                    else if ("Third Prize".equalsIgnoreCase(rank) && rule.getThirdPrizePoints() != null) pts = rule.getThirdPrizePoints();
                    ach.setSuggestedPoints(pts);
                } else {
                    ach.setHasPointRule(false);
                    ach.setSuggestedPoints(0);
                }
            }
        }

        request.setAttribute("adminAchievements", achievements);
        request.setAttribute("adminRole", role);
        request.getRequestDispatcher("/admin_dashboard.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");
        String role = user.getRole();

        // Security check
        if (role == null || (!role.equals("teacher") && !role.equals("academic_admin"))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied");
            return;
        }

        String action = request.getParameter("action");
        String achievementId = request.getParameter("id");

        if (action != null && achievementId != null) {
            // Institution guard: verify the achievement belongs to a student from the same institution
            Achievement targetAchievement = achievementDAO.getAchievementById(achievementId);
            if (targetAchievement != null) {
                User achievementOwner = userDAO.getUserById(targetAchievement.getUserId());
                if (achievementOwner == null || !java.util.Objects.equals(achievementOwner.getInstitution(), user.getInstitution())) {
                    response.sendRedirect(request.getContextPath() + "/admin/achievements?error=access");
                    return;
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/achievements?error=notfound");
                return;
            }

            // Workflow guard: teachers act only on 'pending' items from students in their own
            // groups; academic admins act only on items a teacher has 'forwarded'. Without this,
            // an admin could approve an item that never went through teacher review, and either
            // role could change items that were already rejected or approved.
            String currentStatus = targetAchievement.getStatus();
            String requiredStatus = role.equals("teacher") ? "pending" : "forwarded";
            if (!requiredStatus.equals(currentStatus)) {
                response.sendRedirect(request.getContextPath() + "/admin/achievements?error=invalid_status");
                return;
            }
            if (role.equals("teacher")) {
                boolean managesStudent = groupDAO.getStudentsByTeacherId(user.getId()).stream()
                        .anyMatch(s -> s.getId().equals(targetAchievement.getUserId()));
                if (!managesStudent) {
                    response.sendRedirect(request.getContextPath() + "/admin/achievements?error=access");
                    return;
                }
            }

            String newStatus = null;

            if (role.equals("teacher")) {
                if (action.equals("forward")) {
                    newStatus = "forwarded";
                } else if (action.equals("reject")) {
                    newStatus = "rejected";
                }
            } else if (role.equals("academic_admin")) {
                if (action.equals("approve")) {
                    newStatus = "approved";
                } else if (action.equals("reject")) {
                    newStatus = "rejected";
                }
            }

            if (newStatus != null) {
                boolean success;
                if ("approved".equals(newStatus)) {
                    // Automatically look up the configured point value
                    Achievement achievement = achievementDAO.getAchievementById(achievementId);
                    int suggestedPoints = 0;
                    boolean isOverridden = false;
                    int assignedPoints = 0;
                    if (achievement != null) {
                        com.jmsolutionss.models.ActivityPointRule rule = pointRuleDAO.getRuleForStudentAchievement(
                                achievement.getUserId(), achievement.getCategoryId());
                        
                        if (rule != null) {
                            suggestedPoints = rule.getPointValue();
                            String rank = achievement.getPrizeRank();
                            if ("First Prize".equalsIgnoreCase(rank) && rule.getFirstPrizePoints() != null) suggestedPoints = rule.getFirstPrizePoints();
                            else if ("Second Prize".equalsIgnoreCase(rank) && rule.getSecondPrizePoints() != null) suggestedPoints = rule.getSecondPrizePoints();
                            else if ("Third Prize".equalsIgnoreCase(rank) && rule.getThirdPrizePoints() != null) suggestedPoints = rule.getThirdPrizePoints();
                            assignedPoints = suggestedPoints;
                        }
                        
                        String assignedPointsStr = request.getParameter("assignedPoints");
                        if (assignedPointsStr != null && !assignedPointsStr.trim().isEmpty()) {
                            try {
                                assignedPoints = Integer.parseInt(assignedPointsStr.trim());
                                if (assignedPoints != suggestedPoints) {
                                    isOverridden = true;
                                }
                            } catch (NumberFormatException ignored) {}
                        }
                    }

                    // Apply points and update status
                    success = achievementDAO.updateAchievementStatusAndPoints(achievementId, newStatus, assignedPoints);

                    // Log the point assignment for audit
                    if (success) {
                        ActivityPointLog log = new ActivityPointLog();
                        log.setAchievementId(achievementId);
                        log.setAdminUserId(user.getId());
                        log.setSuggestedPoints(suggestedPoints);
                        log.setAssignedPoints(assignedPoints);
                        log.setOverridden(isOverridden);
                        pointRuleDAO.logPointAssignment(log);
                    }
                } else {
                    success = achievementDAO.updateAchievementStatus(achievementId, newStatus);
                }
                
                if (success) {
                    // Send notification to student if academic admin takes action
                    if (role.equals("academic_admin")) {
                        String studentId = targetAchievement.getUserId();
                        String title = "approved".equals(newStatus) ? "Achievement Approved" : "Achievement Rejected";
                        String message = "Your achievement '" + targetAchievement.getTitle() + "' has been " + newStatus + " by the Academic Admin.";
                        
                        Notification notification = new Notification();
                        notification.setId("notif-" + UUID.randomUUID().toString());
                        notification.setUserId(studentId);
                        notification.setTitle(title);
                        notification.setMessage(message);
                        notification.setRead(false);
                        notification.setCreatedAt(new Timestamp(System.currentTimeMillis()));
                        notificationDAO.createNotification(notification);
                    }

                    response.sendRedirect(request.getContextPath() + "/admin/achievements?success=1");
                    return;
                }
            }
        }

        response.sendRedirect(request.getContextPath() + "/admin/achievements?error=1");
    }
}
