package com.jmsolutionss.models;

public class RejectedAchievementDTO {
    private String name;
    private String admissionNumber;
    private String registerNumber;
    private String achievementTitle;
    private String categoryName;

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getAdmissionNumber() { return admissionNumber; }
    public void setAdmissionNumber(String admissionNumber) { this.admissionNumber = admissionNumber; }
    public String getRegisterNumber() { return registerNumber; }
    public void setRegisterNumber(String registerNumber) { this.registerNumber = registerNumber; }
    public String getAchievementTitle() { return achievementTitle; }
    public void setAchievementTitle(String achievementTitle) { this.achievementTitle = achievementTitle; }
    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }
}
