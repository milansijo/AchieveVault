package com.jmsolutionss.utils;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Utility for handling standard Servlet operations,
 * such as error rendering.
 */
public class ServletUtils {

    /**
     * Forwards the request back to the specified JSP page with an error message.
     */
    public static void forwardWithError(HttpServletRequest request, HttpServletResponse response, String jspPath, String errorMessage) throws ServletException, IOException {
        request.setAttribute("error", errorMessage);
        request.getRequestDispatcher(jspPath).forward(request, response);
    }
}
