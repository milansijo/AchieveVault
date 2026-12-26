package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.IUserDAO;
import com.jmsolutionss.dao.UserDAO;
import com.jmsolutionss.models.User;

import com.jmsolutionss.dao.ICourseDAO;
import com.jmsolutionss.dao.CourseDAO;
import com.jmsolutionss.models.Course;
import com.jmsolutionss.dao.IInstitutionDAO;
import com.jmsolutionss.dao.InstitutionDAO;
import com.jmsolutionss.models.Institution;
import java.util.List;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private transient IUserDAO userDAO;
    private transient ICourseDAO courseDAO;
    private transient IInstitutionDAO institutionDAO;

    public void init() {
        userDAO = new UserDAO();
        courseDAO = new CourseDAO();
        institutionDAO = new InstitutionDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/LoginServlet");
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Self-registration is disabled in this platform. Users must be created by administrators.
        response.sendRedirect(request.getContextPath() + "/login.jsp?error=Registration_Disabled");
    }
}
