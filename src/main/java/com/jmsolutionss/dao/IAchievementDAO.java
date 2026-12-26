package com.jmsolutionss.dao;

import com.jmsolutionss.models.Achievement;
import java.util.List;
import java.util.Map;

public interface IAchievementDAO {
    boolean addAchievement(Achievement a);

    List<Achievement> getAchievementsByUserId(String userId);

    List<Achievement> getAchievementsByUserIdFiltered(String userId, String type, String status,
            String categoryId, String search);

    Achievement getAchievementById(String id);

    boolean updateAchievement(Achievement a);

    boolean deleteAchievement(String id);

    List<Achievement> getAchievementsByStatus(String status);
    List<Achievement> getAchievementsByStatusAndInstitution(String status, String institution);
    boolean updateAchievementStatus(String id, String status);
    boolean updateAchievementStatusAndPoints(String id, String status, int points);
    
    int getTotalActivityPointsByUserId(String userId);

    /** Returns monthly counts by type for a given year: month (1-12) -> [academic, extracurricular, professional] */
    Map<Integer, int[]> getMonthlyCountsByType(String userId, int year);

    /** Returns category name -> count for the user */
    Map<String, Long> getCategoryCountsByUserId(String userId);

    /** Returns status -> count for the user */
    Map<String, Long> getStatusCountsByUserId(String userId);

    /** Returns count of achievements for a specific month/year */
    int getCountForMonth(String userId, int year, int month);

    /** Returns achievements for a specific user under a specific category */
    List<Achievement> getAchievementsByUserIdAndCategory(String userId, String categoryId);

    /** Returns per-institution achievement status counts: institution -> [pending, forwarded, approved] */
    java.util.Map<String, int[]> getAchievementCountsByInstitution();
}
