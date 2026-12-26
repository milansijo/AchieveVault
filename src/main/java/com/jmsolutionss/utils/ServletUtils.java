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

    /**
     * Returns value as a single-quoted JavaScript string literal that is safe to place
     * inside a &lt;script&gt; block: escapes backslashes, quotes, line breaks, and the
     * characters &lt; &gt; &amp; (so "&lt;/script&gt;" cannot close the block).
     */
    public static String jsString(String value) {
        if (value == null) {
            return "''";
        }
        StringBuilder sb = new StringBuilder(value.length() + 2).append('\'');
        for (char c : value.toCharArray()) {
            switch (c) {
                case '\\': sb.append("\\\\"); break;
                case '\'': sb.append("\\'"); break;
                case '"': sb.append("\\\""); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '<': sb.append("\\u003C"); break;
                case '>': sb.append("\\u003E"); break;
                case '&': sb.append("\\u0026"); break;
                case '\u2028': sb.append("\\u2028"); break;
                case '\u2029': sb.append("\\u2029"); break;
                default:
                    if (c < 0x20) {
                        sb.append(String.format("\\u%04X", (int) c));
                    } else {
                        sb.append(c);
                    }
            }
        }
        return sb.append('\'').toString();
    }
}
