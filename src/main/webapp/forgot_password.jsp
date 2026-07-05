<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AchieveVault - Forgot Password</title>

    <!-- Favicon -->
    <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/favicon.svg">

    <!-- Bootstrap CSS & Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css" rel="stylesheet">

    <!-- Custom CSS (includes Inter font) -->
    <link href="css/style.css?v=2.0" rel="stylesheet">
</head>

<body>
    <div class="auth-wrapper">
        <div class="card auth-card shadow-lg border-0">
            <div class="auth-logo">
                <i class="bi bi-shield-check"></i> AchieveVault
            </div>
            <h4 class="text-center fw-bold mb-1">Forgot Password</h4>
            <p class="text-center text-muted mb-4 small">Enter your email to request a password reset</p>

            <% String message = (String) request.getAttribute("message");
               if (message != null) { %>
                <div class="alert alert-info py-2 small border-0" role="alert">
                    <i class="bi bi-info-circle-fill me-2"></i> <c:out value="${message}" />
                </div>
            <% } %>

            <form action="forgot-password" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                <div class="mb-4">
                    <label for="email" class="form-label">Email Address</label>
                    <input type="email" class="form-control" id="email" name="email"
                        placeholder="you@institution.edu" required>
                </div>

                <button type="submit" class="btn btn-primary w-100 py-2 fw-semibold mb-3">Send Reset Link</button>
            </form>

            <div class="text-center small">
                <a href="login.jsp" class="text-decoration-none fw-semibold"
                    style="color: var(--cb-primary);"><i class="bi bi-arrow-left me-1"></i>Back to login</a>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>

</html>
