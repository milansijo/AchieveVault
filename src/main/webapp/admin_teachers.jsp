<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/favicon.svg">
    <jsp:include page="includes/header.jsp" />
    <title>Manage Teachers - AchieveVault</title>
</head>
<body class="bg-light">

    <jsp:include page="includes/sidebar.jsp" />

    <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content">
        <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
            <div>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb mb-1">
                        <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/dashboard" class="text-decoration-none">Academic Admin</a></li>
                        <li class="breadcrumb-item active" aria-current="page">Teachers</li>
                    </ol>
                </nav>
                <h1 class="h2 d-flex align-items-center gap-2 mb-0">
                    <i class="bi bi-person-workspace cb-icon" style="color: #6366f1;"></i>
                    Manage Teachers
                </h1>
            </div>
            <div class="btn-toolbar mb-2 mb-md-0">
                <a href="${pageContext.request.contextPath}/admin/teachers?action=create" class="btn btn-primary d-flex align-items-center gap-2 shadow-sm">
                    <i class="bi bi-person-plus"></i> Create Teacher
                </a>
            </div>
        </div>

        <c:if test="${param.error == 'updateFailed'}">
            <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
                <i class="bi bi-exclamation-triangle-fill me-2"></i>Update failed. The email address might already be in use.
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>

        <c:if test="${param.success == 'created'}">
            <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> Teacher account created successfully.
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>
        <c:if test="${param.success == 'profileUpdated'}">
            <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> Teacher profile updated successfully.
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>
        <c:if test="${param.success == 'deleted'}">
            <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> Teacher profile deleted successfully.
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>
        <c:if test="${param.error == 'delete_failed'}">
            <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i> Failed to delete teacher profile.
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>

        <!-- Teachers Table -->
        <div class="card border-0 shadow-sm rounded-4 overflow-hidden">
            <div class="card-header bg-white border-bottom py-3 d-flex align-items-center justify-content-between flex-wrap gap-2">
                <h6 class="mb-0 fw-semibold text-secondary d-flex align-items-center gap-2">
                    <i class="bi bi-people"></i> Teachers in ${fn:escapeXml(sessionScope.user.institution)}
                </h6>
                <div class="d-flex align-items-center gap-2">
                    <div class="input-group" style="max-width: 280px;">
                        <span class="input-group-text bg-white border-end-0"><i class="bi bi-search text-muted"></i></span>
                        <input type="text" class="form-control border-start-0 ps-0" id="teacherSearchInput"
                               placeholder="Search by name or email" autocomplete="off">
                    </div>
                    <span class="badge bg-primary rounded-pill px-3 py-2" id="teacherCount">${teachers.size()} Total</span>
                </div>
            </div>
            
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0" id="teachersTable">
                    <thead class="bg-light text-secondary" style="font-size: 0.85rem; letter-spacing: 0.5px;">
                        <tr>
                            <th class="ps-4 py-3 fw-medium">NAME</th>
                            <th class="py-3 fw-medium">EMAIL</th>
                            <th class="py-3 fw-medium">DEPARTMENT</th>
                            <th class="py-3 fw-medium text-center">STATUS</th>
                            <th class="py-3 pe-4 fw-medium text-end">ACTIONS</th>
                        </tr>
                    </thead>
                    <tbody class="border-top-0">
                        <c:forEach var="teacher" items="${teachers}">
                            <tr class="teacher-row">
                                <td class="ps-4 py-3 fw-semibold text-dark">${fn:escapeXml(teacher.name)}</td>
                                <td class="py-3 text-muted">${fn:escapeXml(teacher.email)}</td>
                                <td class="py-3 text-muted">${fn:escapeXml(not empty teacher.departmentName ? teacher.departmentName : '—')}</td>
                                <td class="py-3 text-center">
                                    <c:choose>
                                        <c:when test="${teacher.active}">
                                            <span class="badge bg-success-subtle text-success border border-success-subtle rounded-pill px-3">Active</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-danger-subtle text-danger border border-danger-subtle rounded-pill px-3">Inactive</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="py-3 pe-4 text-end">
                                    <div class="d-flex justify-content-end gap-2">
                                        <button type="button" class="btn btn-sm btn-outline-primary" data-bs-toggle="modal" data-bs-target="#editTeacherModal" data-arg0="${fn:escapeXml(teacher.name)}" data-arg1="${fn:escapeXml(teacher.email)}" data-arg2="${fn:escapeXml(teacher.department)}" onclick="prepareEditTeacher('${teacher.id}', this.dataset.arg0, this.dataset.arg1, this.dataset.arg2)">
                                            <i class="bi bi-pencil me-1"></i>Edit
                                        </button>
                                        <form action="${pageContext.request.contextPath}/admin/teachers" method="POST" class="d-inline">
                                            <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="id" value="${teacher.id}">
                                            <button type="button" class="btn btn-sm btn-outline-danger d-inline-flex align-items-center gap-1" data-bs-toggle="modal" data-bs-target="#deleteTeacherModal${teacher.id}" title="Delete Profile">
                                                <i class="bi bi-trash"></i> Delete
                                            </button>
                                            
                                            <!-- Delete Confirmation Modal -->
                                            <div class="modal fade text-start" id="deleteTeacherModal${teacher.id}" tabindex="-1" aria-labelledby="deleteTeacherModalLabel${teacher.id}" aria-hidden="true">
                                                <div class="modal-dialog modal-dialog-centered">
                                                    <div class="modal-content border-0 shadow">
                                                        <div class="modal-header border-bottom-0 pb-0">
                                                            <h5 class="modal-title fw-bold text-danger" id="deleteTeacherModalLabel${teacher.id}">
                                                                <i class="bi bi-exclamation-triangle-fill me-2"></i> Delete Teacher Account
                                                            </h5>
                                                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                                        </div>
                                                        <div class="modal-body text-wrap text-start text-dark">
                                                            <p>Are you sure you want to delete the teacher account for <strong>"<c:out value="${teacher.name}" />"</strong>?</p>
                                                            <p class="mb-0 text-danger small">WARNING: Deleting this teacher account will permanently remove their profile and all associated data. This action cannot be undone.</p>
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
                        
                        <c:if test="${empty teachers}">
                            <tr id="emptyStateRow">
                                <td colspan="4" class="text-center py-5">
                                    <div class="d-flex flex-column align-items-center justify-content-center text-muted">
                                        <i class="bi bi-person-x fs-1 mb-2 opacity-50"></i>
                                        <p class="mb-0 fw-medium">No teachers found</p>
                                        <small class="opacity-75">Click 'Create Teacher' to add one</small>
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
                <p class="text-muted fw-medium mb-0">No teachers match your search</p>
                <small class="text-muted opacity-75">Try a different name or email</small>
            </div>
        </div>
    </main>

    <!-- Edit Teacher Modal -->
    <div class="modal fade" id="editTeacherModal" tabindex="-1" aria-labelledby="editTeacherModalLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content border-0 shadow" style="border-radius: var(--cb-radius);">
                <div class="modal-header border-bottom-0 pb-0">
                    <h5 class="modal-title fw-bold" id="editTeacherModalLabel">Edit Teacher Profile</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="${pageContext.request.contextPath}/admin/teachers" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                    <input type="hidden" name="action" value="update_profile">
                    <input type="hidden" name="teacherId" id="editTeacherId">
                    <div class="modal-body">
                        <div class="mb-3">
                            <label for="editTeacherName" class="form-label fw-medium">Full Name</label>
                            <input type="text" class="form-control" id="editTeacherName" name="name" required>
                        </div>
                        <div class="mb-3">
                            <label for="editTeacherEmail" class="form-label fw-medium">Email Address</label>
                            <input type="email" class="form-control" id="editTeacherEmail" name="email" required>
                        </div>
                        <div class="mb-3">
                            <label for="editTeacherDepartment" class="form-label fw-medium">Department</label>
                            <select class="form-select" id="editTeacherDepartment" name="department" required>
                                <option value="" disabled>Select Department</option>
                                <c:forEach var="dept" items="${departments}">
                                    <option value="${dept.id}">${fn:escapeXml(dept.name)}</option>
                                </c:forEach>
                            </select>
                        </div>
                    </div>
                    <div class="modal-footer border-top-0 pt-0">
                        <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary">Save Changes</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <jsp:include page="includes/footer.jsp" />

    <script>
    (function() {
        var searchInput = document.getElementById('teacherSearchInput');
        var table = document.getElementById('teachersTable');
        var countBadge = document.getElementById('teacherCount');
        var noResults = document.getElementById('noSearchResults');
        if (!searchInput || !table) return;

        var rows = table.querySelectorAll('tbody tr.teacher-row');
        var totalCount = rows.length;

        searchInput.addEventListener('input', function() {
            var query = this.value.toLowerCase().trim();
            var visibleCount = 0;

            rows.forEach(function(row) {
                var cells = row.querySelectorAll('td');
                var name = (cells[0] ? cells[0].textContent : '').toLowerCase();
                var email = (cells[1] ? cells[1].textContent : '').toLowerCase();

                if (query === '' || name.indexOf(query) !== -1 || email.indexOf(query) !== -1) {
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

    function prepareEditTeacher(id, name, email, department) {
        document.getElementById('editTeacherId').value = id;
        document.getElementById('editTeacherName').value = name;
        document.getElementById('editTeacherEmail').value = email;
        document.getElementById('editTeacherDepartment').value = department;
    }
    </script>
</body>
</html>
