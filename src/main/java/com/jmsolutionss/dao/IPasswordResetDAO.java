package com.jmsolutionss.dao;

import com.jmsolutionss.models.PasswordResetToken;

public interface IPasswordResetDAO {
    boolean saveToken(PasswordResetToken token);
    PasswordResetToken getToken(String token);
    boolean markTokenAsUsed(String token);
    boolean deleteToken(String token);
}
