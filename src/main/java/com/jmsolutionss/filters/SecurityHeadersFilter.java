package com.jmsolutionss.filters;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebFilter("/*")
public class SecurityHeadersFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
            
        if (response instanceof HttpServletResponse) {
            HttpServletResponse res = (HttpServletResponse) response;
            HttpServletRequest req = (HttpServletRequest) request;
            
            // Protect against Clickjacking
            res.setHeader("X-Frame-Options", "DENY");
            
            // Prevent MIME sniffing
            res.setHeader("X-Content-Type-Options", "nosniff");
            
            // Defend against XSS
            res.setHeader("X-XSS-Protection", "1; mode=block");
            
            // Strict Transport Security (HSTS) — only set when actually using HTTPS
            // Setting HSTS over plain HTTP is meaningless and can cause issues
            if (req.isSecure() || "https".equalsIgnoreCase(req.getHeader("X-Forwarded-Proto"))) {
                res.setHeader("Strict-Transport-Security", "max-age=31536000; includeSubDomains");
            }
            
            // Referrer Policy
            res.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");
            
            // Content Security Policy (Basic default policy, can be customized)
            res.setHeader("Content-Security-Policy", "default-src 'self' https://cdn.jsdelivr.net https://accounts.google.com; script-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net https://accounts.google.com; style-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net https://fonts.googleapis.com https://accounts.google.com; img-src 'self' data: https:; font-src 'self' https://cdn.jsdelivr.net https://fonts.gstatic.com;");
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}
