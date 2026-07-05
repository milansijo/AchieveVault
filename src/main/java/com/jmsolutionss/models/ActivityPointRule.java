package com.jmsolutionss.models;

import java.sql.Timestamp;

public class ActivityPointRule {
    private String id;
    private String groupId;
    private String categoryId;
    private int pointValue;
    private Integer firstPrizePoints;
    private Integer secondPrizePoints;
    private Integer thirdPrizePoints;
    private String updatedBy;
    private Timestamp updatedAt;

    // Derived display fields
    private String groupName;
    private String categoryName;

    public ActivityPointRule() {}

    // Getters and Setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getGroupId() { return groupId; }
    public void setGroupId(String groupId) { this.groupId = groupId; }

    public String getCategoryId() { return categoryId; }
    public void setCategoryId(String categoryId) { this.categoryId = categoryId; }

    public int getPointValue() { return pointValue; }
    public void setPointValue(int pointValue) { this.pointValue = pointValue; }

    public Integer getFirstPrizePoints() { return firstPrizePoints; }
    public void setFirstPrizePoints(Integer firstPrizePoints) { this.firstPrizePoints = firstPrizePoints; }

    public Integer getSecondPrizePoints() { return secondPrizePoints; }
    public void setSecondPrizePoints(Integer secondPrizePoints) { this.secondPrizePoints = secondPrizePoints; }

    public Integer getThirdPrizePoints() { return thirdPrizePoints; }
    public void setThirdPrizePoints(Integer thirdPrizePoints) { this.thirdPrizePoints = thirdPrizePoints; }

    public String getUpdatedBy() { return updatedBy; }
    public void setUpdatedBy(String updatedBy) { this.updatedBy = updatedBy; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }

    public String getGroupName() { return groupName; }
    public void setGroupName(String groupName) { this.groupName = groupName; }

    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }
}
