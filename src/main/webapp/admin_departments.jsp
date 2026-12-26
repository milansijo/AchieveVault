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
                    <li class="breadcrumb-item active" aria-current="page">Departments</li>
                </ol>
            </nav>
            <h1 class="h2 fw-bold" style="color: var(--cb-dark);">Manage Departments</h1>
            <p class="text-muted"><i class="bi bi-building me-1"></i> <c:out value="${institutionName}" /></p>
        </div>
    </div>

    <!-- Error Alert -->
    <c:if test="${not empty error}">
        <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
            <i class="bi bi-exclamation-triangle-fill fs-5"></i>
            <div><strong>Error!</strong> <c:out value="${error}" /></div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>
    <c:if test="${not empty param.error}">
        <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
            <i class="bi bi-exclamation-triangle-fill fs-5"></i>
            <div><strong>Error!</strong> <c:out value="${param.error}" /></div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>

    <!-- Success Alert -->
    <c:if test="${not empty param.success}">
        <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
            <i class="bi bi-check-circle-fill fs-5"></i>
            <div><strong>Success!</strong> <c:out value="${param.success}" /></div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>
    <c:if test="${not empty success}">
        <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
            <i class="bi bi-check-circle-fill fs-5"></i>
            <div><strong>Success!</strong> <c:out value="${success}" /></div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>

    <!-- Departments Table -->
    <div class="card border-0 shadow-sm mb-4">
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0" style="font-size: 0.95rem;">
                    <thead class="table-light">
                        <tr>
                            <th scope="col" class="py-3 px-4 fw-semibold text-muted" style="width: 60px;">#</th>
                            <th scope="col" class="py-3 px-4 fw-semibold text-muted">Department Name</th>
                            <th scope="col" class="py-3 px-4 fw-semibold text-muted text-end" style="width: 200px;">Actions</th>
                        </tr>
                    </thead>
                    <tbody class="border-top-0">
                        <c:choose>
                            <c:when test="${empty departments}">
                                <tr>
                                    <td colspan="3" class="text-center py-5">
                                        <div class="text-muted">
                                            <i class="bi bi-building fs-1 d-block mb-3"></i>
                                            <h5 class="fw-semibold text-dark">No departments added yet</h5>
                                            <p class="mb-0">Use the form below to add one.</p>
                                        </div>
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach items="${departments}" var="dept" varStatus="i">
                                    <!-- Display Row -->
                                    <tr id="row-display-${dept.id}">
                                        <td class="px-4 py-3 text-muted">${i.count}</td>
                                        <td class="px-4 py-3 fw-semibold text-dark"><c:out value="${dept.name}" /></td>
                                        <td class="px-4 py-3 text-end">
                                            <div class="d-flex justify-content-end gap-2">
                                                <button type="button" class="btn btn-sm btn-outline-primary"
                                                        data-arg0="${fn:escapeXml(dept.name)}" onclick="toggleEdit(${dept.id}, this.dataset.arg0)">
                                                    <i class="bi bi-pencil me-1"></i>Edit
                                                </button>
                                                <form action="${pageContext.request.contextPath}/admin/departments" method="POST" class="d-inline">
                                                    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="departmentId" value="${dept.id}">
                                                    <button type="button" class="btn btn-sm btn-outline-danger" data-bs-toggle="modal" data-bs-target="#deleteDeptModal${dept.id}">
                                                        <i class="bi bi-trash me-1"></i>Delete
                                                    </button>
                                                    
                                                    <!-- Delete Confirmation Modal -->
                                                    <div class="modal fade text-start" id="deleteDeptModal${dept.id}" tabindex="-1" aria-labelledby="deleteDeptModalLabel${dept.id}" aria-hidden="true">
                                                        <div class="modal-dialog modal-dialog-centered">
                                                            <div class="modal-content border-0 shadow">
                                                                <div class="modal-header border-bottom-0 pb-0">
                                                                    <h5 class="modal-title fw-bold text-danger" id="deleteDeptModalLabel${dept.id}">
                                                                        <i class="bi bi-exclamation-triangle-fill me-2"></i> Delete Department
                                                                    </h5>
                                                                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                                                </div>
                                                                <div class="modal-body text-wrap text-start text-dark" style="white-space: normal;">
                                                                    <p>Are you sure you want to delete the department <strong>"<c:out value="${dept.name}" />"</strong>?</p>
                                                                    <p class="mb-0 text-danger small">WARNING: This action cannot be undone.</p>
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
                                    <!-- Edit Row (hidden by default) -->
                                    <tr id="row-edit-${dept.id}" style="display:none">
                                        <td class="px-4 py-3 text-muted">${i.count}</td>
                                        <td colspan="2" class="px-4 py-3">
                                            <form action="${pageContext.request.contextPath}/admin/departments" method="POST" class="d-flex align-items-center gap-2">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                                <input type="hidden" name="action" value="edit">
                                                <input type="hidden" name="departmentId" value="${dept.id}">
                                                <input type="text" name="name" value="${fn:escapeXml(dept.name)}" class="form-control form-control-sm" required>
                                                <button type="submit" class="btn btn-sm btn-success">
                                                    <i class="bi bi-check-lg me-1"></i>Save
                                                </button>
                                                <button type="button" class="btn btn-sm btn-outline-secondary"
                                                        onclick="toggleEdit(${dept.id}, '')">
                                                    Cancel
                                                </button>
                                            </form>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Add New Department Card -->
    <div class="card border-0 shadow-sm">
        <div class="card-header bg-white fw-semibold py-3 px-4 border-bottom">
            <i class="bi bi-plus-circle me-2"></i>Add New Department
        </div>
        <div class="card-body px-4 py-4">
            <form action="${pageContext.request.contextPath}/admin/departments" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                <input type="hidden" name="action" value="add">
                <div class="row g-3 align-items-end">
                    <div class="col-md-8">
                        <label for="departmentName" class="form-label fw-semibold">Department Name</label>
                        <input type="text" name="name" id="departmentName" class="form-control"
                               placeholder="e.g. Computer Science" required>
                    </div>
                    <div class="col-md-4">
                        <button type="submit" class="btn btn-primary w-100">
                            <i class="bi bi-plus-lg me-1"></i>Add Department
                        </button>
                    </div>
                </div>
            </form>
        </div>
    </div>

</main>

<script>
function toggleEdit(deptId, currentName) {
    var displayRow = document.getElementById('row-display-' + deptId);
    var editRow = document.getElementById('row-edit-' + deptId);
    if (displayRow.style.display === 'none') {
        displayRow.style.display = '';
        editRow.style.display = 'none';
    } else {
        displayRow.style.display = 'none';
        editRow.style.display = '';
        if (currentName) {
            editRow.querySelector('input[name="name"]').value = currentName;
        }
    }
}
</script>

<jsp:include page="includes/footer.jsp" />
