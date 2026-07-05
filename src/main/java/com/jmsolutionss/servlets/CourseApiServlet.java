package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.CourseDAO;
import com.jmsolutionss.dao.ICourseDAO;
import com.jmsolutionss.models.Course;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * REST-style API endpoint that returns courses for a given institution and department
 * as JSON. Used dynamically by frontend to populate course dropdowns based on department selection.
 */
@WebServlet("/api/courses")
public class CourseApiServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient ICourseDAO courseDAO;

    @Override
    public void init() throws ServletException {
        courseDAO = new CourseDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        String institutionName = request.getParameter("institutionName");
        String departmentName = request.getParameter("departmentName");
        PrintWriter out = response.getWriter();

        if (institutionName == null || institutionName.trim().isEmpty() || departmentName == null || departmentName.trim().isEmpty()) {
            out.print("[]");
            out.flush();
            return;
        }

        List<Course> courses = courseDAO.getCoursesByInstitutionAndDepartment(institutionName, departmentName);

        // Build JSON array manually
        StringBuilder json = new StringBuilder("[");
        for (int i = 0; i < courses.size(); i++) {
            Course course = courses.get(i);
            if (i > 0) json.append(",");
            json.append("{");
            json.append("\"id\":\"").append(escapeJson(course.getId())).append("\",");
            json.append("\"name\":\"").append(escapeJson(course.getName())).append("\"");
            json.append("}");
        }
        json.append("]");

        out.print(json.toString());
        out.flush();
    }

    private String escapeJson(String value) {
        if (value == null) return "";
        return value.replace("\\", "\\\\")
                     .replace("\"", "\\\"")
                     .replace("\n", "\\n")
                     .replace("\r", "\\r")
                     .replace("\t", "\\t");
    }
}
