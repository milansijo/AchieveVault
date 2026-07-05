package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.DepartmentDAO;
import com.jmsolutionss.dao.IDepartmentDAO;
import com.jmsolutionss.dao.InstitutionDAO;
import com.jmsolutionss.dao.IInstitutionDAO;
import com.jmsolutionss.models.Department;
import com.jmsolutionss.models.Institution;
import com.jmsolutionss.models.User;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/departments")
public class AdminDepartmentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IDepartmentDAO departmentDAO;
    private transient IInstitutionDAO institutionDAO;

    public void init() {
        departmentDAO = new DepartmentDAO();
        institutionDAO = new InstitutionDAO();
    }

    private String getInstitutionIdByName(String name) {
        List<Institution> allInstitutions = institutionDAO.getAllInstitutions();
        for (Institution inst : allInstitutions) {
            if (inst.getName().equals(name)) {
                return inst.getId();
            }
        }
        return null;
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/LoginServlet");
            return;
        }
        User currentUser = (User) session.getAttribute("user");
        if (!"academic_admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String institutionName = currentUser.getInstitution();
        if (institutionName == null || institutionName.isEmpty()) {
            request.setAttribute("error", "Your account has no institution assigned.");
            request.getRequestDispatcher("/admin_departments.jsp").forward(request, response);
            return;
        }

        String institutionId = getInstitutionIdByName(institutionName);
        if (institutionId == null) {
            request.setAttribute("error", "Institution not found in database.");
            request.getRequestDispatcher("/admin_departments.jsp").forward(request, response);
            return;
        }

        List<Department> departmentList = departmentDAO.getDepartmentsByInstitution(institutionId);

        request.setAttribute("departments", departmentList);
        request.setAttribute("institutionId", institutionId);
        request.setAttribute("institutionName", institutionName);

        request.getRequestDispatcher("/admin_departments.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/LoginServlet");
            return;
        }
        User currentUser = (User) session.getAttribute("user");
        if (!"academic_admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String institutionName = currentUser.getInstitution();
        String institutionId = getInstitutionIdByName(institutionName);
        
        if (institutionId == null) {
            response.sendRedirect(request.getContextPath() + "/admin/departments?error=institution_not_found");
            return;
        }

        String action = request.getParameter("action");

        if ("add".equals(action)) {
            String name = request.getParameter("name");
            if (name == null || name.trim().isEmpty()) {
                forwardWithError(request, response, institutionId, institutionName, "Department name cannot be empty");
                return;
            }
            boolean success = departmentDAO.addDepartment(name.trim(), institutionId);
            if (success) {
                response.sendRedirect(request.getContextPath() + "/admin/departments?success=Department+added+successfully");
            } else {
                forwardWithError(request, response, institutionId, institutionName, "Failed to add department. Please try again.");
                return;
            }

        } else if ("edit".equals(action)) {
            String name = request.getParameter("name");
            String departmentIdStr = request.getParameter("departmentId");
            if (name == null || name.trim().isEmpty()) {
                forwardWithError(request, response, institutionId, institutionName, "Department name cannot be empty");
                return;
            }
            int departmentId = Integer.parseInt(departmentIdStr);
            
            // Verify ownership
            Department existing = departmentDAO.getDepartmentById(departmentId);
            if (existing == null || !existing.getInstitutionId().equals(institutionId)) {
                response.sendRedirect(request.getContextPath() + "/admin/departments?error=unauthorized");
                return;
            }

            boolean success = departmentDAO.updateDepartment(departmentId, name.trim());
            if (success) {
                response.sendRedirect(request.getContextPath() + "/admin/departments?success=Department+updated+successfully");
            } else {
                forwardWithError(request, response, institutionId, institutionName, "Failed to update department.");
                return;
            }

        } else if ("delete".equals(action)) {
            String departmentIdStr = request.getParameter("departmentId");
            int departmentId = Integer.parseInt(departmentIdStr);

            // Verify ownership
            Department existing = departmentDAO.getDepartmentById(departmentId);
            if (existing == null || !existing.getInstitutionId().equals(institutionId)) {
                response.sendRedirect(request.getContextPath() + "/admin/departments?error=unauthorized");
                return;
            }

            boolean success = departmentDAO.deleteDepartment(departmentId);
            if (success) {
                response.sendRedirect(request.getContextPath() + "/admin/departments?success=Department+deleted+successfully");
            } else {
                forwardWithError(request, response, institutionId, institutionName, "Failed to delete department.");
                return;
            }
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/departments");
        }
    }

    private void forwardWithError(HttpServletRequest request, HttpServletResponse response,
            String institutionId, String institutionName, String errorMessage) throws ServletException, IOException {

        List<Department> departmentList = departmentDAO.getDepartmentsByInstitution(institutionId);

        request.setAttribute("departments", departmentList);
        request.setAttribute("institutionId", institutionId);
        request.setAttribute("institutionName", institutionName);
        request.setAttribute("error", errorMessage);

        request.getRequestDispatcher("/admin_departments.jsp").forward(request, response);
    }
}
