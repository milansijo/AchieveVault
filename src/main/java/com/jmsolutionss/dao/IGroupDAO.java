package com.jmsolutionss.dao;

import com.jmsolutionss.models.StudentGroup;
import com.jmsolutionss.models.User;
import java.util.List;

public interface IGroupDAO {

    // Student Group CRUD
    boolean createGroup(StudentGroup group);
    StudentGroup getGroupById(String groupId);
    List<StudentGroup> getGroupsByInstitution(String institution);
    List<StudentGroup> getGroupsByInstitutionAndDepartment(String institution, String department);
    boolean updateGroup(StudentGroup group);
    boolean archiveGroup(String groupId);
    boolean unarchiveGroup(String groupId);
    boolean deleteGroup(String groupId);

    // Student ↔ Group membership
    boolean addStudentToGroup(String groupId, String userId);
    boolean removeStudentFromGroup(String userId);
    List<User> getStudentsByGroupId(String groupId);
    List<User> getUnassignedStudents(String institution);
    List<User> getUnassignedStudentsByDepartment(String institution, String department);
    String getGroupIdForStudent(String userId);
    StudentGroup getGroupForStudent(String userId);

    // Teacher ↔ Group assignment
    boolean assignTeacherToGroup(String groupId, String teacherId, String assignedBy);
    boolean unassignTeacherFromGroup(String groupId, String teacherId);
    List<User> getTeachersByGroupId(String groupId);
    List<StudentGroup> getGroupsByTeacherId(String teacherId);
    List<User> getStudentsByTeacherId(String teacherId);

    // Export Reports
    List<com.jmsolutionss.models.PointsSummaryDTO> getPointsSummaryForGroup(String groupId);
    List<com.jmsolutionss.models.RejectedAchievementDTO> getRejectedAchievementsForGroup(String groupId);

    // Institution Metrics
    java.util.Map<String, Integer> getGroupCountsByInstitution();
}
