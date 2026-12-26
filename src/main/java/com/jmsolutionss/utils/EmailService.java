package com.jmsolutionss.utils;

import jakarta.servlet.ServletContext;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URI;
import java.nio.charset.StandardCharsets;

public class EmailService {

    public static void sendPasswordResetEmail(ServletContext context, String toAddress, String resetLink) throws Exception {
        String brevoKey = System.getenv("BREVO_API_KEY");
        if (brevoKey == null || brevoKey.trim().isEmpty()) {
            System.out.println("======================================================");
            System.out.println("DEV MOCK EMAIL - Brevo API key is missing.");
            System.out.println("To: " + toAddress);
            System.out.println("Password Reset Link: " + resetLink);
            System.out.println("======================================================");
            return;
        }

        // Standard Brevo Transactional Email API (v3)
        HttpURLConnection conn = (HttpURLConnection) URI.create("https://api.brevo.com/v3/smtp/email").toURL().openConnection();
        
        conn.setRequestMethod("POST");
        conn.setRequestProperty("api-key", brevoKey.trim());
        conn.setRequestProperty("Content-Type", "application/json");
        conn.setRequestProperty("Accept", "application/json");
        conn.setDoOutput(true);

        // Escape strings to prevent JSON injection
        String safeToAddress = escapeJsonString(toAddress);
        String safeResetLink = escapeJsonString(resetLink);

        // Using Template ID 8 as created in the Brevo Dashboard
        String jsonInputString = "{"
            + "\"to\": [{\"email\": \"" + safeToAddress + "\"}],"
            + "\"templateId\": 8,"
            + "\"params\": {"
            + "\"RESET_LINK\": \"" + safeResetLink + "\""
            + "}"
            + "}";

        try (OutputStream os = conn.getOutputStream()) {
            byte[] input = jsonInputString.getBytes(StandardCharsets.UTF_8);
            os.write(input, 0, input.length);
        }

        int responseCode = conn.getResponseCode();
        if (responseCode >= 400) {
            throw new Exception("Failed to send transactional email via Brevo. HTTP Response Code: " + responseCode);
        }
    }

    private static String escapeJsonString(String str) {
        if (str == null) return "";
        return str.replace("\\", "\\\\")
                  .replace("\"", "\\\"")
                  .replace("\b", "\\b")
                  .replace("\f", "\\f")
                  .replace("\n", "\\n")
                  .replace("\r", "\\r")
                  .replace("\t", "\\t");
    }
}
