package com.jmsolutionss.dao;

import com.jmsolutionss.models.Goal;
import java.util.List;

public interface IGoalDAO {
    boolean addGoal(Goal goal);

    List<Goal> getGoalsByUserId(String userId);

    Goal getGoalById(String id);

    boolean updateGoal(Goal goal);

    boolean deleteGoal(String id);
}
