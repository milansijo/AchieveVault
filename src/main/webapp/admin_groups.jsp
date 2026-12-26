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
      <p class="text-muted mb-0 small">Manage student groups within your institution</p>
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
  <c:if test="${param.error == 'unauthorized'}">
    <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-shield-exclamation me-2"></i>You are not authorized to perform that action.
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
  <c:if test="${param.success == 'deleted'}">
    <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill me-2"></i>Group deleted successfully!
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  </c:if>
  <c:if test="${param.success == 'archived'}">
    <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill me-2"></i>Group archived successfully!
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  </c:if>
  <c:if test="${param.success == 'unarchived'}">
    <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill me-2"></i>Group unarchived successfully!
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  </c:if>

  <c:if test="${unassignedCount > 0}">
    <div class="alert alert-warning border-0 shadow-sm d-flex align-items-center gap-2 mb-3" role="alert">
      <i class="bi bi-exclamation-triangle-fill"></i>
      <div><strong>${unassignedCount} student(s)</strong> are not assigned to any group.</div>
    </div>
  </c:if>

  <!-- Groups List -->
  <c:if test="${showList}">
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
                          <a href="${pageContext.request.contextPath}/admin/groups?action=detail&groupId=${g.id}" class="btn btn-sm btn-outline-primary" title="View Details">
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
                                <form action="${pageContext.request.contextPath}/admin/groups" method="POST">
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

                          <c:choose>
                            <c:when test="${g.archived}">
                              <form action="${pageContext.request.contextPath}/admin/groups" method="POST" class="d-inline">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                <input type="hidden" name="action" value="unarchive">
                                <input type="hidden" name="groupId" value="${g.id}">
                                <button type="submit" class="btn btn-sm btn-outline-success" title="Unarchive"><i class="bi bi-arrow-counterclockwise"></i></button>
                              </form>
                            </c:when>
                            <c:otherwise>
                              <form action="${pageContext.request.contextPath}/admin/groups" method="POST" class="d-inline">
                                <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                <input type="hidden" name="action" value="archive">
                                <input type="hidden" name="groupId" value="${g.id}">
                                <button type="button" class="btn btn-sm btn-outline-secondary" data-bs-toggle="modal" data-bs-target="#archiveGroupModal${g.id}" title="Archive"><i class="bi bi-archive"></i></button>

                                <!-- Archive Confirmation Modal -->
                                <div class="modal fade text-start" id="archiveGroupModal${g.id}" tabindex="-1" aria-hidden="true">
                                    <div class="modal-dialog modal-dialog-centered">
                                        <div class="modal-content border-0 shadow">
                                            <div class="modal-header border-bottom-0 pb-0">
                                                <h5 class="modal-title fw-bold text-secondary">
                                                    <i class="bi bi-archive-fill me-2"></i> Archive Group
                                                </h5>
                                                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                            </div>
                                            <div class="modal-body text-wrap text-start text-dark" style="white-space: normal;">
                                                <p>Are you sure you want to archive the group <strong>"<c:out value="${g.groupName}" />"</strong>?</p>
                                            </div>
                                            <div class="modal-footer border-top-0 pt-0">
                                                <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancel</button>
                                                <button type="submit" class="btn btn-secondary">Yes, Archive It</button>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                              </form>
                            </c:otherwise>
                          </c:choose>
                          <form action="${pageContext.request.contextPath}/admin/groups" method="POST" class="d-inline">
                            <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="groupId" value="${g.id}">
                            <button type="button" class="btn btn-sm btn-outline-danger" data-bs-toggle="modal" data-bs-target="#deleteGroupModal${g.id}" title="Delete"><i class="bi bi-trash"></i></button>

                            <!-- Delete Confirmation Modal -->
                            <div class="modal fade text-start" id="deleteGroupModal${g.id}" tabindex="-1" aria-hidden="true">
                                <div class="modal-dialog modal-dialog-centered">
                                    <div class="modal-content border-0 shadow">
                                        <div class="modal-header border-bottom-0 pb-0">
                                            <h5 class="modal-title fw-bold text-danger">
                                                <i class="bi bi-exclamation-triangle-fill me-2"></i> Delete Group
                                            </h5>
                                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                        </div>
                                        <div class="modal-body text-wrap text-start text-dark" style="white-space: normal;">
                                            <p>Are you sure you want to permanently delete the group <strong>"<c:out value="${g.groupName}" />"</strong>?</p>
                                            <p class="mb-0 text-danger small">WARNING: All student assignments, teacher assignments, and point rules will be lost.</p>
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
                </c:otherwise>
              </c:choose>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  </c:if>

  <!-- Create Group Modal -->
  <div class="modal fade" id="createGroupModal" tabindex="-1">
    <div class="modal-dialog">
      <div class="modal-content border-0 shadow">
        <div class="modal-header border-0">
          <h5 class="modal-title fw-bold"><i class="bi bi-plus-circle me-2 text-warning"></i>Create Student Group</h5>
          <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
        </div>
        <form action="${pageContext.request.contextPath}/admin/groups" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
          <input type="hidden" name="action" value="createGroup">
          <div class="modal-body">
            <div class="mb-3">
              <label for="groupName" class="form-label fw-semibold">Group Name <span class="text-danger">*</span></label>
              <input type="text" class="form-control" id="groupName" name="groupName" placeholder="e.g. FY BTech CSE 2024-28" required>
            </div>
            <div class="mb-3">
              <label for="department" class="form-label fw-semibold">Department <span class="text-danger">*</span></label>
              <select class="form-select" id="department" name="department" required>
                <option value="">Select Department...</option>
                <c:forEach var="dept" items="${departments}">
                  <option value="${dept.id}">${fn:escapeXml(dept.name)}</option>
                </c:forEach>
              </select>
              <div class="form-text text-muted">Only students from this department can be added to the group.</div>
            </div>
            <div class="mb-3">
              <label for="course" class="form-label fw-semibold">Course / Program <span class="text-danger">*</span></label>
              <select class="form-select" id="course" name="course" required disabled>
                <option value="">Select Department First...</option>
              </select>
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
<span id="institutionNameData" data-value="${fn:escapeXml(sessionScope.user.institution)}" hidden></span>
<script>
  document.addEventListener('DOMContentLoaded', function() {
      var institutionName = document.getElementById('institutionNameData').dataset.value;
      var deptSelect = document.getElementById('department');
      var courseSelect = document.getElementById('course');

      deptSelect.addEventListener('change', function() {
          var deptId = this.value;
          var deptName = this.options[this.selectedIndex].text;
          
          courseSelect.innerHTML = '<option value="">Loading courses...</option>';
          courseSelect.disabled = true;

          if (!deptId) {
              courseSelect.innerHTML = '<option value="">Select Department First...</option>';
              return;
          }

          fetch('${pageContext.request.contextPath}/api/courses?institutionName=' + encodeURIComponent(institutionName) + '&departmentName=' + encodeURIComponent(deptName))
              .then(res => res.json())
              .then(courses => {
                  courseSelect.innerHTML = '<option value="">Select Course...</option>';
                  if (courses.length === 0) {
                      courseSelect.innerHTML = '<option value="">No courses found for this department</option>';
                  } else {
                      courses.forEach(c => {
                          // Note: admin_groups creates groups with course=name
                          courseSelect.innerHTML += '<option value="' + c.name + '">' + c.name + '</option>';
                      });
                      courseSelect.disabled = false;
                  }
              })
              .catch(err => {
                  console.error(err);
                  courseSelect.innerHTML = '<option value="">Error loading courses</option>';
              });
      });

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
          // End year must come after start year
          for (var i = selectedStartYear + 1; i <= selectedStartYear + 10; i++) {
              var option = document.createElement('option');
              option.value = i;
              option.text = i;
              endYearSelect.appendChild(option);
          }
      });
  });
</script>
