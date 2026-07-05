package com.jmsolutionss.dao;

import com.jmsolutionss.models.Category;
import java.util.List;

public interface ICategoryDAO {
    List<Category> getAllCategories();
    
    List<Category> getCategoriesByInstitution(String institution);
    
    List<Category> getCategoriesForInstitution(String institution);

    Category getCategoryById(String id);

    boolean addCategory(Category c);

    boolean updateCategory(Category c);

    boolean deleteCategory(String id);
    
    boolean deleteCategory(String id, String institution);
}
