package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.DepartmentDAO;
import com.jmsolutionss.dao.IDepartmentDAO;
import com.jmsolutionss.dao.InstitutionDAO;
import com.jmsolutionss.dao.IInstitutionDAO;
import com.jmsolutionss.models.Department;
import com.jmsolutionss.models.Institution;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/superadmin/departments")
public class DepartmentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IDepartmentDAO departmentDAO;
    private transient IInstitutionDAO institutionDAO;

    public void init() {
        departmentDAO = new DepartmentDAO();
        institutionDAO = new InstitutionDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/LoginServlet");
            return;
        }
        String role = (String) session.getAttribute("role");
        if (!"super_admin".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String institutionId = request.getParameter("institutionId");

        // Fetch departments for this institution
        List<Department> departmentList = departmentDAO.getDepartmentsByInstitution(institutionId);

        // Fetch institution name for display
        String institutionName = "";
        List<Institution> allInstitutions = institutionDAO.getAllInstitutions();
        for (Institution inst : allInstitutions) {
            if (inst.getId().equals(institutionId)) {
                institutionName = inst.getName();
                break;
            }
        }

        request.setAttribute("departments", departmentList);
        request.setAttribute("institutionId", institutionId);
        request.setAttribute("institutionName", institutionName);

        request.getRequestDispatcher("/superadmin_institution_departments.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/LoginServlet");
            return;
        }
        String role = (String) session.getAttribute("role");
        if (!"super_admin".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String action = request.getParameter("action");
        String institutionId = request.getParameter("institutionId");

        if ("add".equals(action)) {
            String name = request.getParameter("name");
            if (name == null || name.trim().isEmpty()) {
                forwardWithError(request, response, institutionId, "Department name cannot be empty");
                return;
            }
            boolean success = departmentDAO.addDepartment(name.trim(), institutionId);
            if (success) {
                response.sendRedirect(request.getContextPath() + "/superadmin/departments?institutionId=" + institutionId + "&success=Department+added+successfully");
            } else {
                forwardWithError(request, response, institutionId, "Failed to add department. Please try again.");
                return;
            }

        } else if ("edit".equals(action)) {
            String name = request.getParameter("name");
            String departmentIdStr = request.getParameter("departmentId");
            if (name == null || name.trim().isEmpty()) {
                forwardWithError(request, response, institutionId, "Department name cannot be empty");
                return;
            }
            int departmentId = Integer.parseInt(departmentIdStr);
            boolean success = departmentDAO.updateDepartment(departmentId, name.trim());
            if (success) {
                response.sendRedirect(request.getContextPath() + "/superadmin/departments?institutionId=" + institutionId + "&success=Department+updated+successfully");
            } else {
                forwardWithError(request, response, institutionId, "Failed to update department.");
                return;
            }

        } else if ("delete".equals(action)) {
            String departmentIdStr = request.getParameter("departmentId");
            int departmentId = Integer.parseInt(departmentIdStr);
            boolean success = departmentDAO.deleteDepartment(departmentId);
            if (success) {
                response.sendRedirect(request.getContextPath() + "/superadmin/departments?institutionId=" + institutionId + "&success=Department+deleted+successfully");
            } else {
                forwardWithError(request, response, institutionId, "Failed to delete department.");
                return;
            }
        }
    }

    /**
     * Reload the department list and forward back to the JSP with an error message.
     */
    private void forwardWithError(HttpServletRequest request, HttpServletResponse response,
            String institutionId, String errorMessage) throws ServletException, IOException {

        List<Department> departmentList = departmentDAO.getDepartmentsByInstitution(institutionId);

        String institutionName = "";
        List<Institution> allInstitutions = institutionDAO.getAllInstitutions();
        for (Institution inst : allInstitutions) {
            if (inst.getId().equals(institutionId)) {
                institutionName = inst.getName();
                break;
            }
        }

        request.setAttribute("departments", departmentList);
        request.setAttribute("institutionId", institutionId);
        request.setAttribute("institutionName", institutionName);
        request.setAttribute("error", errorMessage);

        request.getRequestDispatcher("/superadmin_institution_departments.jsp").forward(request, response);
    }
}
