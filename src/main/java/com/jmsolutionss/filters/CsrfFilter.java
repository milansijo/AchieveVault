package com.jmsolutionss.filters;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.security.SecureRandom;
import java.util.Base64;

@WebFilter("/*")
public class CsrfFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
            
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);

        // Don't enforce CSRF on purely public endpoints if needed, but safe to generate token always.
        // Generate CSRF token if it doesn't exist
        if (session != null && session.getAttribute("csrfToken") == null) {
            byte[] token = new byte[32];
            new SecureRandom().nextBytes(token);
            session.setAttribute("csrfToken", Base64.getUrlEncoder().withoutPadding().encodeToString(token));
        }

        // Check token on state-changing requests
        if ("POST".equalsIgnoreCase(req.getMethod()) || "PUT".equalsIgnoreCase(req.getMethod()) || "DELETE".equalsIgnoreCase(req.getMethod())) {
            
            // Bypass CSRF for public login/registration
            if (req.getRequestURI().endsWith("/GoogleLoginServlet") || 
                req.getRequestURI().endsWith("/LoginServlet") || 
                req.getRequestURI().endsWith("/RegisterServlet") ||
                req.getRequestURI().endsWith("/forgot-password") ||
                req.getRequestURI().endsWith("/reset-password")) {
                chain.doFilter(request, response);
                return;
            }

            String sessionToken = session != null ? (String) session.getAttribute("csrfToken") : null;
            String requestToken = req.getParameter("csrf_token");

            if (sessionToken == null || !sessionToken.equals(requestToken)) {
                res.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid or missing CSRF token");
                return;
            }
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}
