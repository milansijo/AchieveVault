package com.jmsolutionss.dao;

import com.jmsolutionss.models.ActivityPointLog;
import com.jmsolutionss.models.ActivityPointRule;
import java.util.List;

public interface IPointRuleDAO {

    // Point Rules (Super Admin)
    List<ActivityPointRule> getRulesByGroupId(String groupId);
    List<ActivityPointRule> getAllRulesByInstitution(String institution);
    ActivityPointRule getRuleByGroupAndCategory(String groupId, String categoryId);
    ActivityPointRule getRuleForStudentAchievement(String studentUserId, String categoryId);
    boolean saveOrUpdateRule(ActivityPointRule rule);
    boolean batchSaveRules(List<ActivityPointRule> rules);

    // Point lookup for automatic assignment
    int getPointsForStudentAchievement(String studentUserId, String categoryId);

    // Audit Log
    boolean logPointAssignment(ActivityPointLog log);
    List<ActivityPointLog> getPointLogsByInstitution(String institution, int limit, int offset);
    int getPointLogCount(String institution);

    // Filtered Audit Log (Academic Admin)
    List<ActivityPointLog> getFilteredPointLogs(String institution, String department, String groupId,
            String adminUserId, Boolean overriddenOnly, String dateFrom, String dateTo, int limit, int offset);
    int getFilteredPointLogCount(String institution, String department, String groupId,
            String adminUserId, Boolean overriddenOnly, String dateFrom, String dateTo);
}
