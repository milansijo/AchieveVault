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

        // Generate CSRF token if it doesn't exist
        if (session != null && session.getAttribute("csrfToken") == null) {
            byte[] token = new byte[32];
            new SecureRandom().nextBytes(token);
            session.setAttribute("csrfToken", Base64.getUrlEncoder().withoutPadding().encodeToString(token));
        }

        // Check token on state-changing requests
        if ("POST".equalsIgnoreCase(req.getMethod()) || "PUT".equalsIgnoreCase(req.getMethod()) || "DELETE".equalsIgnoreCase(req.getMethod())) {
            
            String uri = req.getRequestURI();

            // Bypass CSRF for public login/registration endpoints
            if (uri.endsWith("/GoogleLoginServlet") || 
                uri.endsWith("/LoginServlet") || 
                uri.endsWith("/RegisterServlet") ||
                uri.endsWith("/forgot-password") ||
                uri.endsWith("/reset-password")) {
                chain.doFilter(request, response);
                return;
            }

            // multipart/form-data requests are validated too. For servlets annotated with
            // @MultipartConfig, Tomcat parses the parts on getParameter(), so the hidden
            // csrf_token field is readable here. A multipart POST to any other servlet has
            // no readable body token and is rejected, which blocks forged requests that
            // claim to be multipart and carry their parameters in the query string.
            // Clients that cannot send a form field may send the X-CSRF-Token header.
            String sessionToken = session != null ? (String) session.getAttribute("csrfToken") : null;
            String requestToken = req.getHeader("X-CSRF-Token");
            if (requestToken == null) {
                requestToken = req.getParameter("csrf_token");
            }

            if (sessionToken == null || requestToken == null
                    || !java.security.MessageDigest.isEqual(
                        sessionToken.getBytes(java.nio.charset.StandardCharsets.UTF_8),
                        requestToken.getBytes(java.nio.charset.StandardCharsets.UTF_8))) {
                res.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid or missing CSRF token");
                return;
            }
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}
