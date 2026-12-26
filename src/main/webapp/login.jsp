<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>AchieveVault - Sign In</title>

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
                <h4 class="text-center fw-bold mb-1">Welcome Back</h4>
                <p class="text-center text-muted mb-4 small">Sign in to manage your certificates</p>

                <% String error=request.getParameter("error"); if (error !=null) { 
                    String errorMsg = "Invalid email or password.";
                    if ("No_Account_Found_For_Email".equals(error)) {
                        errorMsg = "No account is registered with this Google email. Please contact your admin.";
                    } else if ("Account_Deactivated".equals(error)) {
                        errorMsg = "Your account has been deactivated. Please contact your admin.";
                    } else if (error.startsWith("Google_")) {
                        errorMsg = "Google Sign-In failed. Please try again.";
                    } else if ("Registration_Disabled".equals(error)) {
                        errorMsg = "Self-registration is disabled. Please contact your institution's administrator to create an account.";
                    }
                %>
                    <div class="alert alert-danger py-2 small border-0" role="alert">
                        <i class="bi bi-exclamation-triangle-fill me-2"></i> <%= errorMsg %>
                    </div>
                <% } %>

                        <% String reset=request.getParameter("reset"); if ("success".equals(reset)) { %>
                            <div class="alert alert-success py-2 small border-0" role="alert">
                                <i class="bi bi-check-circle-fill me-2"></i> Your password has been updated. You can now
                                log in with your new credentials.
                            </div>
                            <% } %>

                                <form action="LoginServlet" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                    <div class="mb-3">
                                        <label for="email" class="form-label">Email Address</label>
                                        <input type="email" class="form-control" id="email" name="email"
                                            placeholder="you@institution.edu" required>
                                    </div>

                                    <div class="mb-4">
                                        <label for="password" class="form-label">Password</label>
                                        <div class="password-field-wrapper">
                                            <div class="input-group">
                                                <input type="password" class="form-control" id="password"
                                                    name="password" placeholder="••••••••" required>
                                                <button type="button" class="password-toggle-btn" data-target="password"
                                                    aria-label="Show password">
                                                    <i class="bi bi-eye"></i>
                                                </button>
                                            </div>
                                        </div>
                                    </div>

                                    <button type="submit" class="btn btn-primary w-100 py-2 fw-semibold mb-3">Sign
                                        In</button>
                                    <div class="text-center mb-3">
                                        <a href="forgot-password" class="text-decoration-none small"
                                            style="color: var(--cb-primary);">Forgot password?</a>
                                    </div>

                                    <div class="d-flex align-items-center justify-content-center my-3">
                                        <hr class="flex-grow-1">
                                        <span class="mx-3 text-muted small">OR</span>
                                        <hr class="flex-grow-1">
                                    </div>

                                    <div class="d-flex justify-content-center">
                                        <%
                                            String scheme = request.getHeader("X-Forwarded-Proto");
                                            if (scheme == null) scheme = request.getScheme();
                                            String serverName = request.getServerName();
                                            int serverPort = request.getServerPort();
                                            String portStr = (serverPort == 80 || serverPort == 443) ? "" : ":" + serverPort;
                                            String loginUri = scheme + "://" + serverName + portStr + request.getContextPath() + "/GoogleLoginServlet";
                                        %>
                                        <div id="g_id_onload"
                                            data-client_id="268024990856-8se51cf77tabt4mh9hv3cknjlgjhplsm.apps.googleusercontent.com"
                                            data-context="signin" data-ux_mode="redirect"
                                            data-login_uri="<%= loginUri %>"
                                            data-auto_prompt="false">
                                        </div>
                                        <div class="g_id_signin" data-type="standard" data-shape="rectangular"
                                            data-theme="outline" data-text="signin_with" data-size="large"
                                            data-logo_alignment="left">
                                        </div>
                                    </div>
                                </form>
            </div>
        </div>
        <script src="https://accounts.google.com/gsi/client" async defer></script>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
        <script src="js/password-utils.js"></script>
    </body>

    </html>