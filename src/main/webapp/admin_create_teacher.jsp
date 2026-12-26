<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/favicon.svg">
    <jsp:include page="includes/header.jsp" />
    <title>Create Teacher - AchieveVault</title>
</head>
<body class="bg-light">

    <jsp:include page="includes/sidebar.jsp" />

    <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content">
        <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
            <div>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb mb-1">
                        <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/dashboard" class="text-decoration-none">Academic Admin</a></li>
                        <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/admin/teachers" class="text-decoration-none">Teachers</a></li>
                        <li class="breadcrumb-item active" aria-current="page">Create</li>
                    </ol>
                </nav>
                <h1 class="h2 d-flex align-items-center gap-2 mb-0">
                    <i class="bi bi-person-plus cb-icon" style="color: #6366f1;"></i>
                    Create Teacher Account
                </h1>
            </div>
            <div class="btn-toolbar mb-2 mb-md-0">
                <a href="${pageContext.request.contextPath}/admin/teachers" class="btn btn-outline-secondary d-flex align-items-center gap-2 shadow-sm">
                    <i class="bi bi-arrow-left"></i> Back to List
                </a>
            </div>
        </div>

        <div class="row justify-content-center">
            <div class="col-lg-8">
                <div class="card border-0 shadow-sm rounded-4">
                    <div class="card-header bg-white border-bottom py-3">
                        <h6 class="mb-0 fw-semibold text-secondary d-flex align-items-center gap-2">
                            <i class="bi bi-building"></i> 
                            Creating under Institution: <span class="text-primary">${fn:escapeXml(sessionScope.user.institution)}</span>
                        </h6>
                    </div>
                    <div class="card-body p-4 p-md-5">
                        
                        <c:if test="${not empty error}">
                            <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert">
                                <i class="bi bi-exclamation-triangle-fill me-2"></i> ${fn:escapeXml(error)}
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                        </c:if>

                        <c:choose>
                            <c:when test="${empty departments}">
                                <div class="alert alert-warning" role="alert">
                                    <h4 class="alert-heading"><i class="bi bi-exclamation-triangle"></i> No Departments Found</h4>
                                    <p>You cannot create a teacher account because no predefined departments exist for your institution.</p>
                                    <hr>
                                    <p class="mb-0"><a href="${pageContext.request.contextPath}/admin/departments" class="btn btn-primary">Create Departments First</a></p>
                                </div>
                            </c:when>
                            <c:otherwise>
                        <form action="${pageContext.request.contextPath}/admin/teachers?action=create" method="POST" id="createTeacherForm">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                            
                            <div class="row g-4">
                                <div class="col-md-6">
                                    <div class="form-floating">
                                        <input type="text" class="form-control" id="name" name="name" placeholder="John Doe" required>
                                        <label for="name">Full Name</label>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="form-floating">
                                        <input type="email" class="form-control" id="email" name="email" placeholder="name@example.com" required>
                                        <label for="email">Email address</label>
                                    </div>
                                </div>

                                <div class="col-md-12">
                                    <div class="form-floating">
                                        <select class="form-select" id="department" name="department">
                                            <option value="">Select Department (Optional)...</option>
                                            <c:forEach var="dept" items="${departments}">
                                                <option value="${fn:escapeXml(dept.name)}">${fn:escapeXml(dept.name)}</option>
                                            </c:forEach>
                                        </select>
                                        <label for="department">Department</label>
                                    </div>
                                </div>

                                <!-- Password section with toggle logic from password-utils.js -->
                                <div class="col-md-6">
                                    <div class="form-floating position-relative">
                                        <input type="password" class="form-control" id="password" name="password" 
                                               placeholder="Password" required minlength="6">
                                        <label for="password">Password</label>
                                        <button type="button" class="btn btn-link position-absolute top-50 end-0 translate-middle-y text-muted text-decoration-none" 
                                                id="togglePassword" style="z-index: 5;">
                                            <i class="bi bi-eye"></i>
                                        </button>
                                    </div>
                                    <div class="form-text mt-1">Minimum 6 characters.</div>
                                </div>
                                <div class="col-md-6">
                                    <div class="form-floating position-relative">
                                        <input type="password" class="form-control" id="confirm_password" name="confirm_password" 
                                               placeholder="Confirm Password" required minlength="6">
                                        <label for="confirm_password">Confirm Password</label>
                                        <button type="button" class="btn btn-link position-absolute top-50 end-0 translate-middle-y text-muted text-decoration-none" 
                                                id="toggleConfirmPassword" style="z-index: 5;">
                                            <i class="bi bi-eye"></i>
                                        </button>
                                    </div>
                                    <div class="invalid-feedback" id="passwordMatchError">
                                        Passwords do not match.
                                    </div>
                                </div>
                            </div>
                            
                            <hr class="my-4">
                            
                            <div class="d-flex justify-content-end gap-2">
                                <a href="${pageContext.request.contextPath}/admin/teachers" class="btn btn-light px-4 py-2">Cancel</a>
                                <button type="submit" class="btn btn-primary px-4 py-2 d-flex align-items-center gap-2" id="submitBtn">
                                    <i class="bi bi-person-plus-fill"></i> Create Account
                                </button>
                            </div>
                        </form>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <jsp:include page="includes/footer.jsp" />
    <script src="${pageContext.request.contextPath}/js/password-utils.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            function bindToggle(inputId, btnId) {
                var input = document.getElementById(inputId);
                var btn = document.getElementById(btnId);
                if (!input || !btn) return;
                btn.addEventListener('click', function() {
                    var icon = btn.querySelector('i');
                    if (input.type === 'password') {
                        input.type = 'text';
                        if (icon) icon.className = 'bi bi-eye-slash';
                    } else {
                        input.type = 'password';
                        if (icon) icon.className = 'bi bi-eye';
                    }
                });
            }
            bindToggle('password', 'togglePassword');
            bindToggle('confirm_password', 'toggleConfirmPassword');

            var pwd = document.getElementById('password');
            var cfm = document.getElementById('confirm_password');
            var err = document.getElementById('passwordMatchError');
            var submitBtn = document.getElementById('submitBtn');
            function checkMatch() {
                if (!pwd || !cfm) return;
                var mismatch = cfm.value.length > 0 && pwd.value !== cfm.value;
                cfm.classList.toggle('is-invalid', mismatch);
                if (err) err.style.display = mismatch ? 'block' : '';
                if (submitBtn) submitBtn.disabled = mismatch;
            }
            if (pwd) pwd.addEventListener('input', checkMatch);
            if (cfm) cfm.addEventListener('input', checkMatch);
        });
    </script>
</body>
</html>
