<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/favicon.svg">
    <jsp:include page="includes/header.jsp" />
    <title>Manage Students - AchieveVault</title>
</head>
<body class="bg-light">

    <jsp:include page="includes/sidebar.jsp" />

    <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content">
        <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
            <div>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb mb-1">
                        <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/dashboard" class="text-decoration-none">Academic Admin</a></li>
                        <li class="breadcrumb-item active" aria-current="page">Students</li>
                    </ol>
                </nav>
                <h1 class="h2 d-flex align-items-center gap-2 mb-0">
                    <i class="bi bi-people cb-icon" style="color: #6366f1;"></i>
                    Manage Students
                </h1>
            </div>
            <div class="btn-toolbar mb-2 mb-md-0">
                <a href="${pageContext.request.contextPath}/admin/students?action=create" class="btn btn-primary d-flex align-items-center gap-2 shadow-sm">
                    <i class="bi bi-person-plus"></i> Create Student
                </a>
            </div>
        </div>

        <c:if test="${param.success == 'created'}">
            <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> Student account created successfully.
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>
        <c:if test="${param.error == 'unauthorized'}">
            <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert">
                <i class="bi bi-shield-exclamation me-2"></i> Access denied — you can only view students from your own institution.
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>
        <c:if test="${param.success == 'deleted'}">
            <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> Student profile deleted successfully.
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>
        <c:if test="${param.error == 'delete_failed'}">
            <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i> Failed to delete student profile.
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>

        <!-- Students Table -->
        <div class="card border-0 shadow-sm rounded-4 overflow-hidden">
            <div class="card-header bg-white border-bottom py-3 d-flex align-items-center justify-content-between flex-wrap gap-2">
                <h6 class="mb-0 fw-semibold text-secondary d-flex align-items-center gap-2">
                    <i class="bi bi-people"></i> Students in ${fn:escapeXml(sessionScope.user.institution)}
                </h6>
                <div class="d-flex align-items-center gap-2">
                    <div class="input-group" style="max-width: 300px;">
                        <span class="input-group-text bg-white border-end-0"><i class="bi bi-search text-muted"></i></span>
                        <input type="text" class="form-control border-start-0 ps-0" id="studentSearchInput"
                               placeholder="Search name, admission or register no." autocomplete="off">
                    </div>
                    <span class="badge bg-primary rounded-pill px-3 py-2" id="studentCount">${students.size()} Total</span>
                </div>
            </div>
            
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0" id="studentsTable">
                    <thead class="bg-light text-secondary" style="font-size: 0.85rem; letter-spacing: 0.5px;">
                        <tr>
                            <th class="ps-4 py-3 fw-medium">NAME</th>
                            <th class="py-3 fw-medium">EMAIL</th>
                            <th class="py-3 fw-medium">ADMISSION NO.</th>
                            <th class="py-3 fw-medium">REGISTER NO.</th>
                            <th class="py-3 fw-medium">DEPARTMENT</th>
                            <th class="py-3 fw-medium text-center">ACTIONS</th>
                        </tr>
                    </thead>
                    <tbody class="border-top-0">
                        <c:forEach var="student" items="${students}">
                            <tr class="student-row">
                                <td class="ps-4 py-3 fw-semibold text-dark">${fn:escapeXml(student.name)}</td>
                                <td class="py-3 text-muted">${fn:escapeXml(student.email)}</td>
                                <td class="py-3 text-muted">
                                    <c:choose>
                                        <c:when test="${not empty student.admissionNumber}">${fn:escapeXml(student.admissionNumber)}</c:when>
                                        <c:otherwise><span class="text-muted fst-italic">—</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="py-3 text-muted">
                                    <c:choose>
                                        <c:when test="${not empty student.registerNumber}">${fn:escapeXml(student.registerNumber)}</c:when>
                                        <c:otherwise><span class="text-muted fst-italic">—</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="py-3 text-muted">${fn:escapeXml(not empty student.departmentName ? student.departmentName : '—')}</td>
                                <td class="py-3 text-center">
                                    <div class="d-flex justify-content-center gap-2">
                                        <a href="${pageContext.request.contextPath}/admin/students?action=view&id=${student.id}"
                                           class="btn btn-sm btn-outline-primary d-inline-flex align-items-center gap-1" title="View Profile">
                                            <i class="bi bi-eye"></i> View
                                        </a>
                                        <form action="${pageContext.request.contextPath}/admin/students" method="POST" class="d-inline">
                                            <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="id" value="${student.id}">
                                            <button type="button" class="btn btn-sm btn-outline-danger d-inline-flex align-items-center gap-1" data-bs-toggle="modal" data-bs-target="#deleteStudentModal${student.id}" title="Delete Profile">
                                                <i class="bi bi-trash"></i> Delete
                                            </button>
                                            
                                            <!-- Delete Confirmation Modal -->
                                            <div class="modal fade text-start" id="deleteStudentModal${student.id}" tabindex="-1" aria-labelledby="deleteStudentModalLabel${student.id}" aria-hidden="true">
                                                <div class="modal-dialog modal-dialog-centered">
                                                    <div class="modal-content border-0 shadow">
                                                        <div class="modal-header border-bottom-0 pb-0">
                                                            <h5 class="modal-title fw-bold text-danger" id="deleteStudentModalLabel${student.id}">
                                                                <i class="bi bi-exclamation-triangle-fill me-2"></i> Delete Student Account
                                                            </h5>
                                                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                                        </div>
                                                        <div class="modal-body text-wrap text-start text-dark">
                                                            <p>Are you sure you want to delete the student account for <strong>"<c:out value="${student.name}" />"</strong>?</p>
                                                            <p class="mb-0 text-danger small">WARNING: Deleting this student account will permanently remove their profile and all associated data including their achievements, group memberships, and goal records. This action cannot be undone.</p>
                                                        </div>
                                                        <div class="modal-footer border-top-0 pt-0">
                                                            <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancel</button>
                                                            <button type="submit" class="btn btn-danger">Yes, Delete It</button>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        
                        <c:if test="${empty students}">
                            <tr id="emptyStateRow">
                                <td colspan="6" class="text-center py-5">
                                    <div class="d-flex flex-column align-items-center justify-content-center text-muted">
                                        <i class="bi bi-person-x fs-1 mb-2 opacity-50"></i>
                                        <p class="mb-0 fw-medium">No students found</p>
                                        <small class="opacity-75">Click 'Create Student' to add one</small>
                                    </div>
                                </td>
                            </tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
            <!-- No results message (hidden by default) -->
            <div id="noSearchResults" class="text-center py-4 d-none">
                <i class="bi bi-search fs-3 text-muted d-block mb-2 opacity-50"></i>
                <p class="text-muted fw-medium mb-0">No students match your search</p>
                <small class="text-muted opacity-75">Try a different name, admission number, or register number</small>
            </div>
        </div>
    </main>

    <jsp:include page="includes/footer.jsp" />

    <script>
    (function() {
        var searchInput = document.getElementById('studentSearchInput');
        var table = document.getElementById('studentsTable');
        var countBadge = document.getElementById('studentCount');
        var noResults = document.getElementById('noSearchResults');
        if (!searchInput || !table) return;

        var rows = table.querySelectorAll('tbody tr.student-row');
        var totalCount = rows.length;

        searchInput.addEventListener('input', function() {
            var query = this.value.toLowerCase().trim();
            var visibleCount = 0;

            rows.forEach(function(row) {
                var cells = row.querySelectorAll('td');
                var name = (cells[0] ? cells[0].textContent : '').toLowerCase();
                var admNo = (cells[2] ? cells[2].textContent : '').toLowerCase();
                var regNo = (cells[3] ? cells[3].textContent : '').toLowerCase();

                if (query === '' || name.indexOf(query) !== -1 || admNo.indexOf(query) !== -1 || regNo.indexOf(query) !== -1) {
                    row.style.display = '';
                    visibleCount++;
                } else {
                    row.style.display = 'none';
                }
            });

            if (countBadge) {
                countBadge.textContent = (query === '' ? totalCount + ' Total' : visibleCount + ' of ' + totalCount);
            }
            if (noResults) {
                if (visibleCount === 0 && totalCount > 0 && query !== '') {
                    noResults.classList.remove('d-none');
                } else {
                    noResults.classList.add('d-none');
                }
            }
        });
    })();
    </script>
</body>
</html>
