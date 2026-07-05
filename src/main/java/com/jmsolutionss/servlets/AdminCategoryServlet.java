package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.CategoryDAO;
import com.jmsolutionss.dao.ICategoryDAO;
import com.jmsolutionss.models.Category;
import com.jmsolutionss.models.User;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/categories")
public class AdminCategoryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient ICategoryDAO categoryDAO;

    @Override
    public void init() throws ServletException {
        categoryDAO = new CategoryDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        User currentUser = (User) session.getAttribute("user");
        if (!"academic_admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String institution = currentUser.getInstitution();
        List<Category> categories = categoryDAO.getCategoriesByInstitution(institution);
        
        request.setAttribute("categories", categories);
        request.getRequestDispatcher("/admin_categories.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        User currentUser = (User) session.getAttribute("user");
        if (!"academic_admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String action = request.getParameter("action");
        String institution = currentUser.getInstitution();

        if ("create".equals(action)) {
            Category c = new Category();
            c.setName(request.getParameter("name"));
            c.setType(request.getParameter("type"));
            c.setIcon(request.getParameter("icon"));
            c.setInstitution(institution);
            
            if (categoryDAO.addCategory(c)) {
                response.sendRedirect(request.getContextPath() + "/admin/categories?success=created");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/categories?error=creation_failed");
            }
        } else if ("edit".equals(action)) {
            String id = request.getParameter("id");
            Category existing = categoryDAO.getCategoryById(id);
            if (existing != null && (existing.getInstitution() == null || existing.getInstitution().isEmpty() || institution.equals(existing.getInstitution()))) {
                existing.setName(request.getParameter("name"));
                existing.setType(request.getParameter("type"));
                existing.setIcon(request.getParameter("icon"));
                if (categoryDAO.updateCategory(existing)) {
                    response.sendRedirect(request.getContextPath() + "/admin/categories?success=updated");
                } else {
                    response.sendRedirect(request.getContextPath() + "/admin/categories?error=update_failed");
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/categories?error=unauthorized");
            }
        } else if ("delete".equals(action)) {
            String id = request.getParameter("id");
            // SQL-level institution guard ensures cross-institution deletes are impossible
            if (categoryDAO.deleteCategory(id, institution)) {
                response.sendRedirect(request.getContextPath() + "/admin/categories?success=deleted");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/categories?error=delete_failed");
            }
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/categories");
        }
    }
}
