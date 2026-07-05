package com.jmsolutionss.models;

import java.sql.Date;
import java.sql.Timestamp;

public class Achievement {
    private String id;
    private String userId;
    private String title;
    private String type;
    private String categoryId;
    private String description;
    private String status;
    private int activityPoints;
    private Date date;
    private String documentUrl;
    private String fileName;
    private String fileType;
    private long fileSize;
    private String notes;
    private String prizeRank;
    private boolean isHighlighted;
    private Timestamp createdAt;

    // Derived property for joining with Category
    private Category category;
    
    // Derived properties for joining with User (Admin Dashboard)
    private String userName;
    private String userEmail;

    // Derived properties for rule evaluation
    private int suggestedPoints;
    private boolean hasPointRule;
    private String userDepartment;

    public Achievement() {}

    public String getUserName() { return userName; }
    public void setUserName(String userName) { this.userName = userName; }

    public String getUserEmail() { return userEmail; }
    public void setUserEmail(String userEmail) { this.userEmail = userEmail; }

    public int getSuggestedPoints() { return suggestedPoints; }
    public void setSuggestedPoints(int suggestedPoints) { this.suggestedPoints = suggestedPoints; }

    public boolean getHasPointRule() { return hasPointRule; }
    public boolean isHasPointRule() { return hasPointRule; }
    public void setHasPointRule(boolean hasPointRule) { this.hasPointRule = hasPointRule; }

    public String getUserDepartment() { return userDepartment; }
    public void setUserDepartment(String userDepartment) { this.userDepartment = userDepartment; }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getType() { return type; }
    public void setType(String type) { this.type = type; }

    public String getCategoryId() { return categoryId; }
    public void setCategoryId(String categoryId) { this.categoryId = categoryId; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public int getActivityPoints() { return activityPoints; }
    public void setActivityPoints(int activityPoints) { this.activityPoints = activityPoints; }

    public Date getDate() { return date; }
    public void setDate(Date date) { this.date = date; }

    public String getFormattedDate() {
        if (date == null) return "";
        return new java.text.SimpleDateFormat("dd-MM-yyyy").format(date);
    }

    public String getDocumentUrl() { return documentUrl; }
    public void setDocumentUrl(String documentUrl) { this.documentUrl = documentUrl; }

    public String getFileName() { return fileName; }
    public void setFileName(String fileName) { this.fileName = fileName; }

    public String getFileType() { return fileType; }
    public void setFileType(String fileType) { this.fileType = fileType; }

    public long getFileSize() { return fileSize; }
    public void setFileSize(long fileSize) { this.fileSize = fileSize; }

    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }

    public String getPrizeRank() { return prizeRank; }
    public void setPrizeRank(String prizeRank) { this.prizeRank = prizeRank; }

    public boolean isHighlighted() { return isHighlighted; }
    public void setHighlighted(boolean highlighted) { isHighlighted = highlighted; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public Category getCategory() { return category; }
    public void setCategory(Category category) { this.category = category; }

    /** Returns human-readable file size string */
    public String getFormattedFileSize() {
        if (fileSize <= 0) return "";
        if (fileSize < 1024) return fileSize + " B";
        if (fileSize < 1024 * 1024) return String.format("%.1f KB", fileSize / 1024.0);
        return String.format("%.1f MB", fileSize / (1024.0 * 1024.0));
    }

    /** Returns true if this achievement has an uploaded certificate file */
    public boolean hasFile() {
        return fileName != null && !fileName.isEmpty();
    }
}
