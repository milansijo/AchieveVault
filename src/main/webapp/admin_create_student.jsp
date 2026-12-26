<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/favicon.svg">
    <jsp:include page="includes/header.jsp" />
    <title>Create Student - AchieveVault</title>
</head>
<body class="bg-light">

    <jsp:include page="includes/sidebar.jsp" />

    <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content">
        <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
            <div>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb mb-1">
                        <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/dashboard" class="text-decoration-none">Academic Admin</a></li>
                        <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/admin/students" class="text-decoration-none">Students</a></li>
                        <li class="breadcrumb-item active" aria-current="page">Create</li>
                    </ol>
                </nav>
                <h1 class="h2 d-flex align-items-center gap-2 mb-0">
                    <i class="bi bi-person-plus cb-icon" style="color: #6366f1;"></i>
                    Create Student Account
                </h1>
            </div>
            <div class="btn-toolbar mb-2 mb-md-0">
                <a href="${pageContext.request.contextPath}/admin/students" class="btn btn-outline-secondary d-flex align-items-center gap-2 shadow-sm">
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
                                    <p>You cannot create a student account because no predefined departments exist for your institution.</p>
                                    <hr>
                                    <p class="mb-0"><a href="${pageContext.request.contextPath}/admin/departments" class="btn btn-primary">Create Departments First</a></p>
                                </div>
                            </c:when>
                            <c:otherwise>
                        <form action="${pageContext.request.contextPath}/admin/students?action=create" method="POST" id="createStudentForm">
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

                                <div class="col-md-6">
                                    <div class="form-floating">
                                        <select class="form-select" id="department" name="department" required>
                                            <option value="">Select Department...</option>
                                            <c:forEach var="dept" items="${departments}">
                                                <option value="${fn:escapeXml(dept.name)}">${fn:escapeXml(dept.name)}</option>
                                            </c:forEach>
                                        </select>
                                        <label for="department">Department</label>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="form-floating">
                                        <select class="form-select" id="course_id" name="course_id" required disabled>
                                            <option value="">Select Department first</option>
                                        </select>
                                        <label for="course_id">Course</label>
                                    </div>
                                </div>

                                <div class="col-md-6">
                                    <div class="form-floating">
                                        <input type="text" class="form-control" id="admission_number" name="admission_number" placeholder="ADM2024001" required>
                                        <label for="admission_number">Admission Number</label>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="form-floating">
                                        <input type="text" class="form-control" id="register_number" name="register_number" placeholder="REG2024001" required>
                                        <label for="register_number">Register Number</label>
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
                                <a href="${pageContext.request.contextPath}/admin/students" class="btn btn-light px-4 py-2">Cancel</a>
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
    <span id="institutionNameData" data-value="${fn:escapeXml(sessionScope.user.institution)}" hidden></span>
<script>
        document.addEventListener('DOMContentLoaded', function() {
            // Setup password toggles
            document.getElementById('togglePassword').addEventListener('click', function() {
                const el = document.getElementById('password');
                el.type = el.type === 'password' ? 'text' : 'password';
                this.querySelector('i').className = el.type === 'password' ? 'bi bi-eye' : 'bi bi-eye-slash';
            });
            document.getElementById('toggleConfirmPassword').addEventListener('click', function() {
                const el = document.getElementById('confirm_password');
                el.type = el.type === 'password' ? 'text' : 'password';
                this.querySelector('i').className = el.type === 'password' ? 'bi bi-eye' : 'bi bi-eye-slash';
            });
            
            // Setup real-time validation
            const pwd = document.getElementById('password');
            const confirm = document.getElementById('confirm_password');
            const error = document.getElementById('passwordMatchError');
            function validatePwd() {
                if(confirm.value && pwd.value !== confirm.value) {
                    confirm.classList.add('is-invalid');
                    error.style.display = 'block';
                } else {
                    confirm.classList.remove('is-invalid');
                    error.style.display = 'none';
                }
            }
            pwd.addEventListener('input', validatePwd);
            confirm.addEventListener('input', validatePwd);

            // Course dynamic loading
            const departmentSelect = document.getElementById('department');
            const courseSelect = document.getElementById('course_id');
            const institutionName = document.getElementById('institutionNameData').dataset.value;

            departmentSelect.addEventListener('change', function() {
                const deptId = this.value;
                const deptName = this.options[this.selectedIndex].text;
                if (!deptId) {
                    courseSelect.innerHTML = '<option value="">Select Department first</option>';
                    courseSelect.disabled = true;
                    return;
                }

                courseSelect.innerHTML = '<option value="">Loading courses...</option>';
                courseSelect.disabled = true;

                fetch('${pageContext.request.contextPath}/api/courses?institutionName=' + encodeURIComponent(institutionName) + '&departmentName=' + encodeURIComponent(deptName))
                    .then(response => response.json())
                    .then(courses => {
                        courseSelect.innerHTML = '';
                        if (courses.length === 0) {
                            courseSelect.innerHTML = '<option value="">No courses available</option>';
                            // Leave disabled if no courses? No, let's keep it required so user cannot proceed without a course
                            // as requested "Every field must be required"
                            courseSelect.disabled = true;
                        } else {
                            courseSelect.innerHTML = '<option value="">Select Course...</option>';
                            courses.forEach(course => {
                                const option = document.createElement('option');
                                option.value = course.id;
                                option.textContent = course.name;
                                courseSelect.appendChild(option);
                            });
                            courseSelect.disabled = false;
                        }
                    })
                    .catch(err => {
                        console.error('Error loading courses:', err);
                        courseSelect.innerHTML = '<option value="">Error loading courses</option>';
                        courseSelect.disabled = true;
                    });
            });
        });
    </script>
</body>
</html>
