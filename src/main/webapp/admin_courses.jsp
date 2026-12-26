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
          <li class="breadcrumb-item active" aria-current="page">Course Management</li>
        </ol>
      </nav>
      <h1 class="h2 fw-bold" style="color: var(--cb-dark);">
        <i class="bi bi-journal-bookmark me-2" style="color: #f59e0b;"></i>Course Management
      </h1>
      <p class="text-muted mb-0">
        Managing courses for <strong class="text-dark">${institution}</strong>
      </p>
    </div>
    <button type="button" class="btn btn-primary shadow-sm" data-bs-toggle="modal" data-bs-target="#addCourseModal">
      <i class="bi bi-plus-lg me-1"></i> Add Course
    </button>
  </div>

  <!-- Success / Error Alerts -->
  <c:if test="${param.success == 'added'}">
    <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill fs-5"></i>
      <div>Course created successfully!</div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
  </c:if>
  <c:if test="${param.success == 'updated'}">
    <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill fs-5"></i>
      <div>Course updated successfully!</div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
  </c:if>
  <c:if test="${param.success == 'deleted'}">
    <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill fs-5"></i>
      <div>Course deleted successfully!</div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
  </c:if>
  <c:if test="${not empty param.error}">
    <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-exclamation-triangle-fill fs-5"></i>
      <div>
        <c:choose>
          <c:when test="${param.error == 'unauthorized'}">Access denied — you can only manage courses for your own institution.</c:when>
          <c:when test="${param.error == 'name_required'}">Course name is required.</c:when>
          <c:when test="${param.error == 'duplicate_course'}">A course with that name already exists in the selected department.</c:when>
          <c:when test="${param.error == 'add_failed'}">Failed to create course. Please try again.</c:when>
          <c:when test="${param.error == 'update_failed'}">Failed to update course. Please try again.</c:when>
          <c:when test="${param.error == 'delete_failed'}">Failed to delete course. Please try again.</c:when>
          <c:otherwise>An error occurred. Please try again.</c:otherwise>
        </c:choose>
      </div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
  </c:if>
  <c:if test="${not empty error}">
    <div class="alert alert-warning border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-exclamation-triangle-fill me-2"></i>${fn:escapeXml(error)}
    </div>
  </c:if>

  <!-- Edit Course Inline Form (shown when editing) -->
  <c:if test="${not empty editCourse}">
    <div class="card border-0 shadow-sm mb-4" style="border-radius: var(--cb-radius); border-left: 4px solid #f59e0b;">
      <div class="card-body">
        <h5 class="fw-bold mb-3" style="color: var(--cb-dark);">
          <i class="bi bi-pencil-square me-2" style="color: #f59e0b;"></i>Edit Course
        </h5>
        <form action="${pageContext.request.contextPath}/admin/courses" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
          <input type="hidden" name="action" value="update">
          <input type="hidden" name="courseId" value="${editCourse.id}">
          <div class="row g-3">
            <div class="col-md-4">
              <label for="editName" class="form-label fw-semibold">Course Name</label>
              <input type="text" class="form-control" id="editName" name="name" value="${fn:escapeXml(editCourse.name)}" required>
            </div>
            <div class="col-md-3">
              <label for="editDepartment" class="form-label fw-semibold">Department</label>
              <select class="form-select" id="editDepartment" name="department" required>
                <option value="" disabled>Select Department</option>
                <c:forEach var="dept" items="${departments}">
                  <option value="${fn:escapeXml(dept.name)}" <c:if test="${dept.name == editCourse.department}">selected</c:if>>${fn:escapeXml(dept.name)}</option>
                </c:forEach>
              </select>
            </div>
            <div class="col-md-5 d-flex align-items-end gap-2">
              <button type="submit" class="btn btn-warning flex-grow-1">
                <i class="bi bi-check-lg me-1"></i> Save
              </button>
              <a href="${pageContext.request.contextPath}/admin/courses" class="btn btn-light">Cancel</a>
            </div>
          </div>
        </form>
      </div>
    </div>
  </c:if>

  <!-- Courses Table -->
  <div class="card border-0 shadow-sm" style="border-radius: var(--cb-radius);">
    <div class="card-header bg-white border-bottom-0 pt-3 pb-0 px-4">
      <h5 class="fw-bold mb-0" style="color: var(--cb-dark);">
        <i class="bi bi-list-ul me-2" style="color: #f59e0b;"></i>All Courses
        <c:if test="${not empty courses}">
          <span class="badge bg-warning bg-opacity-10 text-dark ms-2 fw-normal">${courses.size()} courses</span>
        </c:if>
      </h5>
    </div>
    <div class="card-body p-0">
      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0" style="font-size: 0.95rem;">
          <thead class="table-light">
            <tr>
              <th class="py-3 px-4 fw-semibold text-muted">Course Name</th>
              <th class="py-3 px-4 fw-semibold text-muted">Department</th>
              <th class="py-3 px-4 fw-semibold text-muted">Created</th>
              <th class="py-3 px-4 fw-semibold text-muted text-end">Actions</th>
            </tr>
          </thead>
          <tbody>
            <c:choose>
              <c:when test="${empty courses}">
                <tr>
                  <td colspan="4" class="text-center py-5">
                    <div class="text-muted">
                      <i class="bi bi-journal-bookmark fs-1 d-block mb-3"></i>
                      <h5 class="fw-semibold text-dark">No courses yet</h5>
                      <p class="mb-2">Create your first course for ${institution}.</p>
                      <button type="button" class="btn btn-sm btn-primary" data-bs-toggle="modal" data-bs-target="#addCourseModal">
                        <i class="bi bi-plus-circle me-1"></i> Add Course
                      </button>
                    </div>
                  </td>
                </tr>
              </c:when>
              <c:otherwise>
                <c:forEach var="course" items="${courses}">
                  <tr>
                    <td class="px-4 py-3">
                      <div class="d-flex align-items-center gap-2">
                        <div class="rounded-2 d-flex align-items-center justify-content-center" style="width: 36px; height: 36px; background: rgba(245, 158, 11, 0.1); flex-shrink: 0;">
                          <i class="bi bi-journal-bookmark" style="color: #f59e0b;"></i>
                        </div>
                        <span class="fw-semibold text-dark">${fn:escapeXml(course.name)}</span>
                      </div>
                    </td>
                    <td class="px-4 py-3 text-muted">${fn:escapeXml(empty course.department ? '—' : course.department)}</td>
                    <td class="px-4 py-3 text-muted small">${course.createdAt}</td>
                    <td class="px-4 py-3 text-end">
                      <a href="${pageContext.request.contextPath}/admin/courses?action=edit&courseId=${course.id}"
                         class="btn btn-sm btn-outline-warning me-1" title="Edit">
                        <i class="bi bi-pencil"></i> Edit
                      </a>
                      <form action="${pageContext.request.contextPath}/admin/courses" method="POST" class="d-inline">
                        <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                        <input type="hidden" name="action" value="delete">
                        <input type="hidden" name="courseId" value="${course.id}">
                        <button type="button" class="btn btn-sm btn-outline-danger" data-bs-toggle="modal" data-bs-target="#deleteCourseModal${course.id}" title="Delete">
                          <i class="bi bi-trash"></i> Delete
                        </button>
                        
                        <!-- Delete Confirmation Modal -->
                        <div class="modal fade text-start" id="deleteCourseModal${course.id}" tabindex="-1" aria-labelledby="deleteCourseModalLabel${course.id}" aria-hidden="true">
                            <div class="modal-dialog modal-dialog-centered">
                                <div class="modal-content border-0 shadow">
                                    <div class="modal-header border-bottom-0 pb-0">
                                        <h5 class="modal-title fw-bold text-danger" id="deleteCourseModalLabel${course.id}">
                                            <i class="bi bi-exclamation-triangle-fill me-2"></i> Delete Course
                                        </h5>
                                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                    </div>
                                    <div class="modal-body text-wrap text-start text-dark">
                                        <p>Are you sure you want to delete the course <strong>"<c:out value="${course.name}" />"</strong>?</p>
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

</main>

<!-- Add Course Modal -->
<div class="modal fade" id="addCourseModal" tabindex="-1" aria-labelledby="addCourseModalLabel" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content border-0 shadow" style="border-radius: var(--cb-radius);">
      <div class="modal-header border-bottom-0 pb-0">
        <h5 class="modal-title fw-bold" id="addCourseModalLabel">
          <i class="bi bi-plus-circle me-2" style="color: #f59e0b;"></i>Create New Course
        </h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>
      <form action="${pageContext.request.contextPath}/admin/courses" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
        <div class="modal-body">
          <input type="hidden" name="action" value="add">
          <div class="mb-3">
            <label class="form-label small text-muted fw-medium">Institution</label>
            <input type="text" class="form-control bg-light" value="${institution}" disabled>
          </div>
          <div class="mb-3">
            <label for="courseName" class="form-label fw-semibold">Course Name <span class="text-danger">*</span></label>
            <input type="text" class="form-control" id="courseName" name="name"
                   placeholder="e.g. Master of Computer Applications (MCA)" required>
          </div>
          <div class="mb-3">
            <label for="courseDepartment" class="form-label fw-semibold">Department <span class="text-danger">*</span></label>
            <select class="form-select" id="courseDepartment" name="department" required>
              <option value="" disabled selected>Select Department</option>
              <c:forEach var="dept" items="${departments}">
                <option value="${fn:escapeXml(dept.name)}">${fn:escapeXml(dept.name)}</option>
              </c:forEach>
            </select>
          </div>
        </div>
        <div class="modal-footer border-top-0 pt-0">
          <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button>
          <button type="submit" class="btn btn-primary px-4">
            <i class="bi bi-check-lg me-1"></i> Create Course
          </button>
        </div>
      </form>
    </div>
  </div>
</div>

<jsp:include page="includes/footer.jsp" />
