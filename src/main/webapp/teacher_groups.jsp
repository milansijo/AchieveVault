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
          <li class="breadcrumb-item active" aria-current="page">Student Groups</li>
        </ol>
      </nav>
      <h1 class="h2 fw-bold" style="color: var(--cb-dark);">
        <i class="bi bi-collection me-2 text-warning"></i>Student Groups
      </h1>
      <p class="text-muted mb-0 small">Manage student groups within your department</p>
    </div>
    <button class="btn btn-primary btn-sm px-3" data-bs-toggle="modal" data-bs-target="#createGroupModal">
      <i class="bi bi-plus-circle me-1"></i> Create Group
    </button>
  </div>

  <!-- Error Messages -->
  <c:if test="${not empty error}">
    <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-exclamation-triangle-fill me-2"></i>${fn:escapeXml(error)}
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  </c:if>
  <c:if test="${param.error == 'access'}">
    <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-shield-exclamation me-2"></i>You are not authorized to perform that action.
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  </c:if>
  <c:if test="${param.error == 'missingFields'}">
    <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-exclamation-triangle-fill me-2"></i>Please fill in all required fields.
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  </c:if>
  <c:if test="${param.error == 'createFailed'}">
    <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-exclamation-triangle-fill me-2"></i>Failed to create group. Please try again.
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  </c:if>

  <!-- Success messages -->
  <c:if test="${param.success == 'created'}">
    <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill me-2"></i>Group created successfully!
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  </c:if>
  <c:if test="${param.success == 'updated'}">
    <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill me-2"></i>Group updated successfully!
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  </c:if>

  <c:if test="${unassignedCount > 0}">
    <div class="alert alert-warning border-0 shadow-sm d-flex align-items-center gap-2 mb-3" role="alert">
      <i class="bi bi-exclamation-triangle-fill"></i>
      <div><strong>${unassignedCount} student(s)</strong> in your department are not assigned to any group.</div>
    </div>
  </c:if>

  <!-- Groups List -->
    <div class="card border-0 shadow-sm" style="border-radius: var(--cb-radius);">
      <div class="card-body p-0">
        <div class="table-responsive">
          <table class="table table-hover align-middle mb-0" style="font-size: 0.95rem;">
            <thead class="table-light">
              <tr>
                <th class="py-3 px-4 fw-semibold text-muted">Group Name</th>
                <th class="py-3 px-4 fw-semibold text-muted">Department</th>
                <th class="py-3 px-4 fw-semibold text-muted">Course</th>
                <th class="py-3 px-4 fw-semibold text-muted">Academic Year</th>
                <th class="py-3 px-4 fw-semibold text-muted text-center">Students</th>
                <th class="py-3 px-4 fw-semibold text-muted text-center">Teachers</th>
                <th class="py-3 px-4 fw-semibold text-muted text-center">Status</th>
                <th class="py-3 px-4 fw-semibold text-muted text-end">Actions</th>
              </tr>
            </thead>
            <tbody>
              <c:choose>
                <c:when test="${empty groups}">
                  <tr>
                    <td colspan="8" class="text-center py-5">
                      <div class="text-muted">
                        <i class="bi bi-collection fs-1 d-block mb-3"></i>
                        <h5 class="fw-semibold text-dark">No groups yet</h5>
                        <p class="mb-0">Click "Create Group" to get started.</p>
                      </div>
                    </td>
                  </tr>
                </c:when>
                <c:otherwise>
                  <c:forEach var="g" items="${groups}">
                    <tr>
                      <td class="px-4 py-3 fw-semibold text-dark">${fn:escapeXml(g.groupName)}</td>
                      <td class="px-4 py-3">
                        <c:if test="${not empty g.departmentName}"><span class="badge bg-info bg-opacity-10 text-info fw-semibold">${fn:escapeXml(g.departmentName)}</span></c:if>
                      </td>
                      <td class="px-4 py-3 text-muted">${fn:escapeXml(g.course)}</td>
                      <td class="px-4 py-3 text-muted">${g.academicYear}</td>
                      <td class="px-4 py-3 text-center">
                        <span class="badge bg-primary bg-opacity-10 text-primary fw-semibold">${g.studentCount}</span>
                      </td>
                      <td class="px-4 py-3 text-center">
                        <span class="badge bg-success bg-opacity-10 text-success fw-semibold">${g.teacherCount}</span>
                      </td>
                      <td class="px-4 py-3 text-center">
                        <c:choose>
                          <c:when test="${g.archived}"><span class="badge bg-secondary bg-opacity-10 text-secondary">Archived</span></c:when>
                          <c:otherwise><span class="badge bg-success bg-opacity-10 text-success">Active</span></c:otherwise>
                        </c:choose>
                      </td>
                      <td class="px-4 py-3 text-end">
                        <div class="d-flex justify-content-end gap-1">
                          <a href="${pageContext.request.contextPath}/teacher/groups?action=detail&groupId=${g.id}" class="btn btn-sm btn-outline-primary" title="View Details">
                            <i class="bi bi-eye"></i>
                          </a>
                          <button type="button" class="btn btn-sm btn-outline-warning" data-bs-toggle="modal" data-bs-target="#editGroupModal${g.id}" title="Edit Group">
                            <i class="bi bi-pencil"></i>
                          </button>

                          <!-- Edit Group Modal -->
                          <div class="modal fade text-start" id="editGroupModal${g.id}" tabindex="-1">
                            <div class="modal-dialog">
                              <div class="modal-content border-0 shadow">
                                <div class="modal-header border-0">
                                  <h5 class="modal-title fw-bold"><i class="bi bi-pencil me-2 text-warning"></i>Edit Student Group</h5>
                                  <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                </div>
                                <form action="${pageContext.request.contextPath}/teacher/groups" method="POST">
                                  <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                  <input type="hidden" name="action" value="updateGroup">
                                  <input type="hidden" name="groupId" value="${g.id}">
                                  <div class="modal-body">
                                    <div class="mb-3">
                                      <label class="form-label fw-semibold">Group Name <span class="text-danger">*</span></label>
                                      <input type="text" class="form-control" name="groupName" value="${fn:escapeXml(g.groupName)}" required>
                                    </div>
                                    <div class="mb-3 row">
                                      <div class="col-md-6">
                                        <label class="form-label fw-semibold">Course / Program</label>
                                        <input type="text" class="form-control bg-light" value="${fn:escapeXml(g.course)}" disabled>
                                      </div>
                                      <div class="col-md-6">
                                        <label class="form-label fw-semibold">Academic Year</label>
                                        <input type="text" class="form-control bg-light" value="${g.academicYear}" disabled>
                                      </div>
                                    </div>
                                    <div class="mb-3">
                                      <label class="form-label fw-semibold">Description</label>
                                      <textarea class="form-control" name="description" rows="2">${fn:escapeXml(g.description)}</textarea>
                                    </div>
                                  </div>
                                  <div class="modal-footer border-0">
                                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
                                    <button type="submit" class="btn btn-warning"><i class="bi bi-check-lg me-1"></i> Save Changes</button>
                                  </div>
                                </form>
                              </div>
                            </div>
                          </div>
                        </div>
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


  <!-- Create Group Modal -->
  <div class="modal fade" id="createGroupModal" tabindex="-1">
    <div class="modal-dialog">
      <div class="modal-content border-0 shadow">
        <div class="modal-header border-0">
          <h5 class="modal-title fw-bold"><i class="bi bi-plus-circle me-2 text-warning"></i>Create Student Group</h5>
          <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
        </div>
        <form action="${pageContext.request.contextPath}/teacher/groups" method="POST">
          <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
          <input type="hidden" name="action" value="createGroup">
          <div class="modal-body">
            <p class="text-muted small mb-3">
              Group will be created under your department. You will be automatically assigned as a teacher.
            </p>
            <div class="mb-3">
              <label for="groupName" class="form-label fw-semibold">Group Name <span class="text-danger">*</span></label>
              <input type="text" class="form-control" id="groupName" name="groupName" placeholder="e.g. FY MCA 2024-26" required>
            </div>
            <div class="mb-3">
              <label for="course" class="form-label fw-semibold">Course / Program <span class="text-danger">*</span></label>
              <c:choose>
                <c:when test="${not empty courses}">
                  <select class="form-select" id="course" name="course" required>
                    <option value="">Select Course...</option>
                    <c:forEach var="c" items="${courses}">
                      <option value="${fn:escapeXml(c.name)}">${fn:escapeXml(c.name)}</option>
                    </c:forEach>
                  </select>
                </c:when>
                <c:otherwise>
                  <input type="text" class="form-control" id="course" name="course" placeholder="e.g., MCA, MBA, BCA" required>
                </c:otherwise>
              </c:choose>
            </div>
            <div class="mb-3 row">
              <div class="col-md-6">
                <label for="startYear" class="form-label fw-semibold">Start Year <span class="text-danger">*</span></label>
                <select class="form-select" id="startYear" name="startYear" required>
                  <option value="">Select Start Year</option>
                </select>
              </div>
              <div class="col-md-6">
                <label for="endYear" class="form-label fw-semibold">End Year <span class="text-danger">*</span></label>
                <select class="form-select" id="endYear" name="endYear" required disabled>
                  <option value="">Select End Year</option>
                </select>
              </div>
            </div>
            <div class="mb-3">
              <label for="description" class="form-label fw-semibold">Description</label>
              <textarea class="form-control" id="description" name="description" rows="2" placeholder="Optional description..."></textarea>
            </div>
          </div>
          <div class="modal-footer border-0">
            <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
            <button type="submit" class="btn btn-primary"><i class="bi bi-plus-circle me-1"></i> Create Group</button>
          </div>
        </form>
      </div>
    </div>
  </div>

</main>
<jsp:include page="includes/footer.jsp" />
<script>
  document.addEventListener('DOMContentLoaded', function() {
      // Populate year dropdowns
      var startYearSelect = document.getElementById('startYear');
      var endYearSelect = document.getElementById('endYear');
      var currentYear = new Date().getFullYear();
      
      for (var i = currentYear - 10; i <= currentYear + 10; i++) {
          var option = document.createElement('option');
          option.value = i;
          option.text = i;
          startYearSelect.appendChild(option);
      }

      startYearSelect.addEventListener('change', function() {
          var selectedStartYear = parseInt(this.value, 10);
          endYearSelect.innerHTML = '<option value="">Select End Year</option>';
          if (isNaN(selectedStartYear)) {
              endYearSelect.disabled = true;
              return;
          }
          endYearSelect.disabled = false;
          for (var i = selectedStartYear + 1; i <= selectedStartYear + 10; i++) {
              var option = document.createElement('option');
              option.value = i;
              option.text = i;
              endYearSelect.appendChild(option);
          }
      });
  });
</script>
