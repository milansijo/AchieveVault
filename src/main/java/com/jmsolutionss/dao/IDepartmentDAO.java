package com.jmsolutionss.dao;

import com.jmsolutionss.models.Department;
import java.util.List;

public interface IDepartmentDAO {
    List<Department> getDepartmentsByInstitution(String institutionId);

    Department getDepartmentById(int id);

    boolean addDepartment(String name, String institutionId);

    boolean updateDepartment(int id, String name);

    boolean deleteDepartment(int id);
}
