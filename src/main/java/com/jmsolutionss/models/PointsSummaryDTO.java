package com.jmsolutionss.models;

public class PointsSummaryDTO {
    private String name;
    private String admissionNumber;
    private String registerNumber;
    private int totalPoints;

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getAdmissionNumber() { return admissionNumber; }
    public void setAdmissionNumber(String admissionNumber) { this.admissionNumber = admissionNumber; }
    public String getRegisterNumber() { return registerNumber; }
    public void setRegisterNumber(String registerNumber) { this.registerNumber = registerNumber; }
    public int getTotalPoints() { return totalPoints; }
    public void setTotalPoints(int totalPoints) { this.totalPoints = totalPoints; }
}
