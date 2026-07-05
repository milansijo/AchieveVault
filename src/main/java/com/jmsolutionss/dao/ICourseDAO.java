package com.jmsolutionss.dao;

import com.jmsolutionss.models.Course;
import java.util.List;

public interface ICourseDAO {
    boolean createCourse(Course course);
    Course getCourseById(String id);
    List<Course> getCoursesByInstitution(String institution);
    List<Course> getCoursesByInstitutionAndDepartment(String institution, String department);
    List<Course> getAllCourses();
    boolean checkCourseExists(String institution, String department, String name);
    boolean deleteCourse(String id);
    boolean updateCourse(Course course);
}
