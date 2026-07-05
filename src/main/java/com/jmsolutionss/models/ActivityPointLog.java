package com.jmsolutionss.models;

import java.sql.Timestamp;

public class ActivityPointLog {
    private String id;
    private String achievementId;
    private String adminUserId;
    private int suggestedPoints;
    private int assignedPoints;
    private boolean isOverridden;
    private Timestamp loggedAt;

    // Derived display fields
    private String achievementTitle;
    private String adminName;
    private String studentName;
    private String categoryName;
    private String groupName;
    private String departmentName;

    public ActivityPointLog() {}

    // Getters and Setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getAchievementId() { return achievementId; }
    public void setAchievementId(String achievementId) { this.achievementId = achievementId; }

    public String getAdminUserId() { return adminUserId; }
    public void setAdminUserId(String adminUserId) { this.adminUserId = adminUserId; }

    public int getSuggestedPoints() { return suggestedPoints; }
    public void setSuggestedPoints(int suggestedPoints) { this.suggestedPoints = suggestedPoints; }

    public int getAssignedPoints() { return assignedPoints; }
    public void setAssignedPoints(int assignedPoints) { this.assignedPoints = assignedPoints; }

    public boolean isOverridden() { return isOverridden; }
    public void setOverridden(boolean overridden) { isOverridden = overridden; }

    public Timestamp getLoggedAt() { return loggedAt; }
    public void setLoggedAt(Timestamp loggedAt) { this.loggedAt = loggedAt; }

    public String getAchievementTitle() { return achievementTitle; }
    public void setAchievementTitle(String achievementTitle) { this.achievementTitle = achievementTitle; }

    public String getAdminName() { return adminName; }
    public void setAdminName(String adminName) { this.adminName = adminName; }

    public String getStudentName() { return studentName; }
    public void setStudentName(String studentName) { this.studentName = studentName; }

    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }

    public String getGroupName() { return groupName; }
    public void setGroupName(String groupName) { this.groupName = groupName; }

    public String getDepartmentName() { return departmentName; }
    public void setDepartmentName(String departmentName) { this.departmentName = departmentName; }
}
