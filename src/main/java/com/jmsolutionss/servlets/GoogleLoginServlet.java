package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.IUserDAO;
import com.jmsolutionss.dao.UserDAO;
import com.jmsolutionss.models.User;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URI;
import java.net.URL;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/GoogleLoginServlet")
public class GoogleLoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private transient IUserDAO userDAO;

    public void init() {
        userDAO = new UserDAO();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String credential = request.getParameter("credential");

        if (credential == null || credential.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=Missing_Google_Token");
            return;
        }

        try {
            // Verify token with Google's tokeninfo endpoint
            URL url = URI.create("https://oauth2.googleapis.com/tokeninfo?id_token=" + credential).toURL();
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setRequestProperty("Accept", "application/json");

            if (conn.getResponseCode() != 200) {
                response.sendRedirect(request.getContextPath() + "/login.jsp?error=Invalid_Google_Token");
                return;
            }

            BufferedReader br = new BufferedReader(new InputStreamReader((conn.getInputStream())));
            StringBuilder sb = new StringBuilder();
            String output;
            while ((output = br.readLine()) != null) {
                sb.append(output);
            }
            conn.disconnect();

            // Parse JSON response (Requires org.json or similar, let's use simple string parsing or regex if org.json is missing, but Tomcat usually has it if added or we can just parse it)
            // The user has jakarta.mail etc. Do they have org.json?
            // Actually, since this is a simple string, let's parse it without org.json to be safe and avoid missing dependencies.
            String json = sb.toString();
            String email = extractJsonField(json, "email");
            String emailVerifiedStr = extractJsonField(json, "email_verified");

            if (email == null || !"true".equals(emailVerifiedStr)) {
                response.sendRedirect(request.getContextPath() + "/login.jsp?error=Google_Email_Not_Verified");
                return;
            }

            User user = userDAO.getUserByEmail(email);

            if (user != null) {
                if (!user.isActive()) {
                    response.sendRedirect(request.getContextPath() + "/login.jsp?error=Account_Deactivated");
                    return;
                }
                HttpSession session = request.getSession();
                session.setAttribute("user", user);
                session.setAttribute("userId", user.getId());
                session.setAttribute("username", user.getName());
                session.setAttribute("role", user.getRole());
                session.setAttribute("institution", user.getInstitution());

                if ("super_admin".equals(user.getRole())) {
                    response.sendRedirect(request.getContextPath() + "/superadmin/dashboard");
                } else {
                    response.sendRedirect(request.getContextPath() + "/dashboard");
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/login.jsp?error=No_Account_Found_For_Email");
            }
        } catch (Exception e) {
            System.err.println("Error: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=Google_Login_Failed");
        }
    }

    private String extractJsonField(String json, String field) {
        String search = "\"" + field + "\":";
        int index = json.indexOf(search);
        if (index == -1) return null;
        int startIndex = json.indexOf("\"", index + search.length());
        if (startIndex == -1) return null;
        int endIndex = json.indexOf("\"", startIndex + 1);
        if (endIndex == -1) return null;
        return json.substring(startIndex + 1, endIndex);
    }
}
