package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.DepartmentDAO;
import com.jmsolutionss.dao.IDepartmentDAO;
import com.jmsolutionss.models.Department;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * REST-style API endpoint that returns departments for a given institution
 * as JSON. Used by the registration form to dynamically populate the
 * department dropdown when an institution is selected.
 */
@WebServlet("/api/departments")
public class DepartmentApiServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IDepartmentDAO departmentDAO;

    @Override
    public void init() throws ServletException {
        departmentDAO = new DepartmentDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        String institutionId = request.getParameter("institutionId");
        PrintWriter out = response.getWriter();

        if (institutionId == null || institutionId.trim().isEmpty()) {
            out.print("[]");
            out.flush();
            return;
        }

        List<Department> departments = departmentDAO.getDepartmentsByInstitution(institutionId);

        // Build JSON array manually (no external JSON library required)
        StringBuilder json = new StringBuilder("[");
        for (int i = 0; i < departments.size(); i++) {
            Department dept = departments.get(i);
            if (i > 0) json.append(",");
            json.append("{");
            json.append("\"id\":").append(dept.getId()).append(",");
            json.append("\"name\":\"").append(escapeJson(dept.getName())).append("\"");
            json.append("}");
        }
        json.append("]");

        out.print(json.toString());
        out.flush();
    }

    /**
     * Escape special characters for JSON string values.
     */
    private String escapeJson(String value) {
        if (value == null) return "";
        return value.replace("\\", "\\\\")
                     .replace("\"", "\\\"")
                     .replace("\n", "\\n")
                     .replace("\r", "\\r")
                     .replace("\t", "\\t");
    }
}
