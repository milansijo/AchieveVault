package com.jmsolutionss.models;

import java.sql.Timestamp;

public class PasswordResetToken {
    private String token;
    private String userId;
    private Timestamp expiryTimestamp;
    private boolean isUsed;

    public PasswordResetToken() {}

    public PasswordResetToken(String token, String userId, Timestamp expiryTimestamp, boolean isUsed) {
        this.token = token;
        this.userId = userId;
        this.expiryTimestamp = expiryTimestamp;
        this.isUsed = isUsed;
    }

    public String getToken() { return token; }
    public void setToken(String token) { this.token = token; }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }

    public Timestamp getExpiryTimestamp() { return expiryTimestamp; }
    public void setExpiryTimestamp(Timestamp expiryTimestamp) { this.expiryTimestamp = expiryTimestamp; }

    public boolean isUsed() { return isUsed; }
    public void setUsed(boolean used) { isUsed = used; }
}
