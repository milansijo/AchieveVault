package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.InstitutionDAO;
import com.jmsolutionss.dao.IInstitutionDAO;
import com.jmsolutionss.models.Institution;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/superadmin/institutions")
public class InstitutionManagementServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IInstitutionDAO institutionDAO;

    @Override
    public void init() throws ServletException {
        institutionDAO = new InstitutionDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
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

        List<Institution> institutions = institutionDAO.getAllInstitutions();
        request.setAttribute("institutions", institutions);
        request.getRequestDispatcher("/superadmin_institutions.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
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

        if ("add".equals(action)) {
            String name = request.getParameter("name");

            if (name != null && !name.trim().isEmpty()) {
                Institution institution = new Institution();
                institution.setName(name.trim());

                boolean success = institutionDAO.createInstitution(institution);
                if (success) {
                    response.sendRedirect(request.getContextPath() + "/superadmin/institutions?success=added");
                } else {
                    response.sendRedirect(request.getContextPath() + "/superadmin/institutions?error=duplicate");
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/superadmin/institutions?error=empty");
            }
        } else if ("delete".equals(action)) {
            String id = request.getParameter("id");

            boolean success = institutionDAO.deleteInstitution(id);
            if (success) {
                response.sendRedirect(request.getContextPath() + "/superadmin/institutions?success=deleted");
            } else {
                response.sendRedirect(request.getContextPath() + "/superadmin/institutions?error=delete_failed");
            }
        } else {
            response.sendRedirect(request.getContextPath() + "/superadmin/institutions");
        }
    }
}
