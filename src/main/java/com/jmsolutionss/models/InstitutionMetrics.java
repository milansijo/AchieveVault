package com.jmsolutionss.models;

/**
 * DTO holding per-institution aggregate metrics for the Super Admin dashboard.
 */
public class InstitutionMetrics {

    private String institutionName;
    private int studentCount;
    private int teacherCount;
    private int adminCount;
    private int groupCount;
    private int pendingAchievements;
    private int forwardedAchievements;
    private int approvedAchievements;

    public InstitutionMetrics() {}

    public InstitutionMetrics(String institutionName) {
        this.institutionName = institutionName;
    }

    // Getters and Setters
    public String getInstitutionName() { return institutionName; }
    public void setInstitutionName(String institutionName) { this.institutionName = institutionName; }

    public int getStudentCount() { return studentCount; }
    public void setStudentCount(int studentCount) { this.studentCount = studentCount; }

    public int getTeacherCount() { return teacherCount; }
    public void setTeacherCount(int teacherCount) { this.teacherCount = teacherCount; }

    public int getAdminCount() { return adminCount; }
    public void setAdminCount(int adminCount) { this.adminCount = adminCount; }

    public int getGroupCount() { return groupCount; }
    public void setGroupCount(int groupCount) { this.groupCount = groupCount; }

    public int getPendingAchievements() { return pendingAchievements; }
    public void setPendingAchievements(int pendingAchievements) { this.pendingAchievements = pendingAchievements; }

    public int getForwardedAchievements() { return forwardedAchievements; }
    public void setForwardedAchievements(int forwardedAchievements) { this.forwardedAchievements = forwardedAchievements; }

    public int getApprovedAchievements() { return approvedAchievements; }
    public void setApprovedAchievements(int approvedAchievements) { this.approvedAchievements = approvedAchievements; }

    /** Total users across all roles */
    public int getTotalUsers() {
        return studentCount + teacherCount + adminCount;
    }
}
