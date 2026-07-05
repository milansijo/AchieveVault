package com.jmsolutionss.dao;

import com.jmsolutionss.models.Notification;
import java.util.List;

public interface INotificationDAO {
    boolean createNotification(Notification notification);
    List<Notification> getUnreadNotificationsForUser(String userId);
    List<Notification> getAllNotificationsForUser(String userId);
    boolean markAsRead(String notificationId);
    boolean markAllAsRead(String userId);
    int getUnreadCount(String userId);
}
