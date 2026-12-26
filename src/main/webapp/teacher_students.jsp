<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<jsp:include page="includes/header.jsp" />
<jsp:include page="includes/sidebar.jsp" />

<main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content pb-5">

    <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
        <div>
            <nav aria-label="breadcrumb">
                <ol class="breadcrumb mb-1 small text-muted">
                    <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/dashboard" class="text-decoration-none">Dashboard</a></li>
                    <li class="breadcrumb-item active" aria-current="page">My Students</li>
                </ol>
            </nav>
            <h1 class="h2 fw-bold" style="color: var(--cb-dark);">My Students</h1>
        </div>
    </div>

    <c:if test="${param.error == 'access'}">
        <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
            <i class="bi bi-exclamation-triangle-fill fs-5"></i>
            <div><strong>Access Denied.</strong> The student does not belong to your institution.</div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>

    <!-- Summary Card -->
    <div class="row row-cols-1 row-cols-md-3 g-4 mb-4">
        <div class="col">
            <div class="card h-100 p-3 border-0 shadow-sm">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <h6 class="text-muted fw-semibold mb-0">Institution</h6>
                    <div class="bg-primary bg-opacity-10 p-2 rounded text-primary">
                        <i class="bi bi-building"></i>
                    </div>
                </div>
                <h5 class="fw-bold mb-0">${not empty teacherInstitution ? teacherInstitution : 'Not set'}</h5>
            </div>
        </div>
        <div class="col">
            <div class="card h-100 p-3 border-0 shadow-sm">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <h6 class="text-muted fw-semibold mb-0">Total Students</h6>
                    <div class="bg-success bg-opacity-10 p-2 rounded text-success">
                        <i class="bi bi-people"></i>
                    </div>
                </div>
                <h5 class="fw-bold mb-0">${fn:length(students)}</h5>
            </div>
        </div>
        <div class="col">
            <div class="card h-100 p-3 border-0 shadow-sm">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <h6 class="text-muted fw-semibold mb-0">Your Role</h6>
                    <div class="bg-warning bg-opacity-10 p-2 rounded text-warning">
                        <i class="bi bi-shield-check"></i>
                    </div>
                </div>
                <h5 class="fw-bold mb-0 text-capitalize">${sessionScope.user.role}</h5>
            </div>
        </div>
    </div>

    <!-- Search Bar -->
    <div class="card p-3 mb-4 border-0 shadow-sm">
        <form action="${pageContext.request.contextPath}/teacher/students" method="GET" class="d-flex gap-2">
            <div class="input-group">
                <span class="input-group-text bg-light border-end-0"><i class="bi bi-search text-muted"></i></span>
                <input type="text" class="form-control border-start-0 ps-0 bg-light" name="search" placeholder="Search by student name or admission number..." value="${fn:escapeXml(param.search)}">
            </div>
            <button type="submit" class="btn btn-primary px-4">Search</button>
            <c:if test="${not empty param.search}">
                <a href="${pageContext.request.contextPath}/teacher/students" class="btn btn-outline-secondary px-3">Clear</a>
            </c:if>
        </form>
    </div>

    <!-- Students Table -->
    <div class="card p-0 border-0 shadow-sm">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light text-muted small">
                    <tr>
                        <th class="ps-4">Student</th>
                        <th>Email</th>
                        <th>Department</th>
                        <th>Achievements</th>

                        <th class="pe-4 text-end">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <c:choose>
                        <c:when test="${not empty students}">
                            <c:forEach var="s" items="${students}">
                                <tr>
                                    <td class="ps-4">
                                        <div class="d-flex align-items-center py-2">
                                            <c:choose>
                                                <c:when test="${not empty s.avatar}">
                                                    <img src="${pageContext.request.contextPath}/avatar/${s.avatar}" alt="${fn:escapeXml(s.name)}"
                                                         class="rounded-circle me-3" style="width: 40px; height: 40px; object-fit: cover;">
                                                </c:when>
                                                <c:otherwise>
                                                    <div class="bg-primary bg-opacity-10 text-primary rounded-circle d-flex align-items-center justify-content-center me-3"
                                                         style="width: 40px; height: 40px; font-weight: 600;">
                                                        ${fn:escapeXml(not empty s.name ? s.name.substring(0,1).toUpperCase() : '?')}
                                                    </div>
                                                </c:otherwise>
                                            </c:choose>
                                            <div>
                                                <h6 class="mb-0 fw-bold">${fn:escapeXml(s.name)}</h6>
                                                <c:if test="${not empty s.admissionNumber}">
                                                    <div class="small text-muted mt-1" style="font-size: 0.8em;"><i class="bi bi-person-badge me-1"></i>${fn:escapeXml(s.admissionNumber)}</div>
                                                </c:if>
                                            </div>
                                        </div>
                                    </td>
                                    <td class="text-muted small">${fn:escapeXml(s.email)}</td>
                                    <td>
                                        <c:if test="${not empty s.departmentName}">
                                            <span class="badge bg-light text-dark border">${fn:escapeXml(s.departmentName)}</span>
                                        </c:if>
                                    </td>
                                    <td>
                                        <span class="fw-bold" style="color: var(--cb-primary);">
                                            ${achievementCounts[s.id] != null ? achievementCounts[s.id] : 0}
                                        </span>
                                    </td>

                                    <td class="pe-4 text-end">
                                        <a href="${pageContext.request.contextPath}/teacher/students?action=viewProfile&studentId=${s.id}"
                                           class="btn btn-sm btn-primary d-inline-flex align-items-center gap-1">
                                            <i class="bi bi-eye"></i> View Profile
                                        </a>
                                    </td>
                                </tr>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <tr>
                                <td colspan="6" class="text-center py-5 text-muted">
                                    <div class="mb-3"><i class="bi bi-people fs-1 text-light"></i></div>
                                    <h6 class="fw-semibold text-dark">No students found</h6>
                                    <p class="small mb-0">No students are registered under
                                        <strong>${not empty teacherInstitution ? teacherInstitution : 'your institution'}</strong>.
                                    </p>
                                </td>
                            </tr>
                        </c:otherwise>
                    </c:choose>
                </tbody>
            </table>
        </div>

        <!-- Results Count -->
        <div class="card-footer bg-white border-top py-3 d-flex align-items-center justify-content-between">
            <span class="text-muted small">
                Showing ${fn:length(students)} student${fn:length(students) != 1 ? 's' : ''}
            </span>
        </div>
    </div>
</main>

<jsp:include page="includes/footer.jsp" />
