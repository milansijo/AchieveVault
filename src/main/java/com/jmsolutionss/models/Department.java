package com.jmsolutionss.models;

public class Department {
    private int id;
    private String name;
    private String institutionId;
    private String createdAt;

    public Department() {}

    public Department(int id, String name, String institutionId, String createdAt) {
        this.id = id;
        this.name = name;
        this.institutionId = institutionId;
        this.createdAt = createdAt;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getInstitutionId() { return institutionId; }
    public void setInstitutionId(String institutionId) { this.institutionId = institutionId; }

    public String getCreatedAt() { return createdAt; }
    public void setCreatedAt(String createdAt) { this.createdAt = createdAt; }
}
