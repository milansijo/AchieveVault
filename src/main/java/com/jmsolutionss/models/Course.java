package com.jmsolutionss.models;

import java.sql.Timestamp;

public class Course {
    private String id;
    private String institution;
    private String department;
    private String name;
    private String description;
    private String createdBy;
    private Timestamp createdAt;

    public Course() {}

    public Course(String id, String institution, String department, String name, String description, String createdBy, Timestamp createdAt) {
        this.id = id;
        this.institution = institution;
        this.department = department;
        this.name = name;
        this.description = description;
        this.createdBy = createdBy;
        this.createdAt = createdAt;
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getInstitution() { return institution; }
    public void setInstitution(String institution) { this.institution = institution; }

    public String getDepartment() { return department; }
    public void setDepartment(String department) { this.department = department; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getCreatedBy() { return createdBy; }
    public void setCreatedBy(String createdBy) { this.createdBy = createdBy; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
