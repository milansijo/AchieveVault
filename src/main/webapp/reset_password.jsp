<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AchieveVault - Reset Password</title>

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
            <h4 class="text-center fw-bold mb-1">Reset Password</h4>
            <p class="text-center text-muted mb-4 small">Create a new password for your account</p>

            <% String error = (String) request.getAttribute("error");
               if (error != null) { %>
                <div class="alert alert-danger py-2 small border-0" role="alert">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i> <c:out value="${error}" />
                </div>
            <% } %>

            <% String token = (String) request.getAttribute("token");
               if (token != null) { %>
                <form action="reset-password" method="POST" id="resetForm">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                    <input type="hidden" name="token" value="<c:out value='${token}' />">
                    
                    <div class="mb-3">
                        <label for="password" class="form-label">New Password</label>
                        <div class="password-field-wrapper" data-validate="true" data-min-length="6">
                            <div class="input-group">
                                <input type="password" class="form-control" id="password" name="password"
                                    placeholder="••••••••" required minlength="6">
                                <button type="button" class="password-toggle-btn" data-target="password" aria-label="Show password">
                                    <i class="bi bi-eye"></i>
                                </button>
                            </div>
                            <div class="password-validation-feedback"></div>
                        </div>
                    </div>

                    <div class="mb-4">
                        <label for="confirm_password" class="form-label">Confirm Password</label>
                        <div class="password-field-wrapper" data-validate="true" data-min-length="6" data-match-target="password">
                            <div class="input-group">
                                <input type="password" class="form-control" id="confirm_password" name="confirm_password"
                                    placeholder="••••••••" required minlength="6">
                                <button type="button" class="password-toggle-btn" data-target="confirm_password" aria-label="Show password">
                                    <i class="bi bi-eye"></i>
                                </button>
                            </div>
                            <div class="password-validation-feedback"></div>
                        </div>
                    </div>

                    <button type="submit" class="btn btn-primary w-100 py-2 fw-semibold mb-3">Reset Password</button>
                </form>


            <% } else { %>
                <div class="text-center mt-3 mb-4">
                    <a href="forgot-password" class="btn btn-outline-primary btn-sm px-4 py-2">Request New Link</a>
                </div>
            <% } %>

            <div class="text-center small">
                <a href="login.jsp" class="text-decoration-none fw-semibold"
                    style="color: var(--cb-primary);"><i class="bi bi-arrow-left me-1"></i>Back to login</a>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="js/password-utils.js"></script>
</body>

</html>
