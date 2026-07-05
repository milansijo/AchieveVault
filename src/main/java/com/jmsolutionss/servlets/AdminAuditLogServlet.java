package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.*;
import com.jmsolutionss.models.*;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/audit-log")
public class AdminAuditLogServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IPointRuleDAO pointRuleDAO;
    private transient IGroupDAO groupDAO;
    private transient IUserDAO userDAO;
    private transient IDepartmentDAO departmentDAO;
    private transient IInstitutionDAO institutionDAO;

    public void init() {
        pointRuleDAO = new PointRuleDAO();
        groupDAO = new GroupDAO();
        userDAO = new UserDAO();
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
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        User currentUser = (User) session.getAttribute("user");
        if (!"academic_admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String institution = currentUser.getInstitution();

        // Read filter parameters
        String filterDepartment = request.getParameter("department");
        String filterGroupId = request.getParameter("groupId");
        String filterAdminId = request.getParameter("adminId");
        String filterOverrides = request.getParameter("overridesOnly");
        String filterDateFrom = request.getParameter("dateFrom");
        String filterDateTo = request.getParameter("dateTo");

        Boolean overriddenOnly = "true".equals(filterOverrides) ? Boolean.TRUE : null;

        // Pagination
        int page = 1;
        int pageSize = 20;
        try {
            String pageParam = request.getParameter("page");
            if (pageParam != null) page = Integer.parseInt(pageParam);
            if (page < 1) page = 1;
        } catch (NumberFormatException ignored) {}

        int offset = (page - 1) * pageSize;

        // Get filtered data
        int totalLogs = pointRuleDAO.getFilteredPointLogCount(institution, filterDepartment, filterGroupId,
                filterAdminId, overriddenOnly, filterDateFrom, filterDateTo);
        int totalPages = (int) Math.ceil((double) totalLogs / pageSize);

        List<ActivityPointLog> logs = pointRuleDAO.getFilteredPointLogs(institution, filterDepartment, filterGroupId,
                filterAdminId, overriddenOnly, filterDateFrom, filterDateTo, pageSize, offset);

        // Get filter dropdown data (scoped to this institution)
        String institutionId = getInstitutionIdByName(institution);
        List<Department> departments = null;
        if (institutionId != null) {
            departments = departmentDAO.getDepartmentsByInstitution(institutionId);
        }
        System.out.println("[AUDIT LOG DEBUG] User Inst Name: '" + institution + "'");
        System.out.println("[AUDIT LOG DEBUG] Found Inst ID: '" + institutionId + "'");
        System.out.println("[AUDIT LOG DEBUG] Depts size: " + (departments != null ? departments.size() : "null"));
        List<StudentGroup> groups = groupDAO.getGroupsByInstitution(institution);
        List<User> admins = userDAO.getUsersByRoleAndInstitution("academic_admin", institution);

        // Set attributes for JSP
        request.setAttribute("logs", logs);
        request.setAttribute("currentPage", page);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("totalLogs", totalLogs);

        // Filter dropdowns
        request.setAttribute("departments", departments);
        request.setAttribute("groups", groups);
        request.setAttribute("admins", admins);

        // Preserve filter selections
        request.setAttribute("filterDepartment", filterDepartment);
        request.setAttribute("filterGroupId", filterGroupId);
        request.setAttribute("filterAdminId", filterAdminId);
        request.setAttribute("filterOverrides", filterOverrides);
        request.setAttribute("filterDateFrom", filterDateFrom);
        request.setAttribute("filterDateTo", filterDateTo);

        request.getRequestDispatcher("/admin_audit_log.jsp").forward(request, response);
    }
}
