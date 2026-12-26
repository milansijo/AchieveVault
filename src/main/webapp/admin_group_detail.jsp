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
          <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/admin/groups" class="text-decoration-none">Student Groups</a></li>
          <li class="breadcrumb-item active" aria-current="page">${fn:escapeXml(group.groupName)}</li>
        </ol>
      </nav>
      <h1 class="h2 fw-bold" style="color: var(--cb-dark);">
        ${fn:escapeXml(group.groupName)}
        <c:if test="${not empty group.departmentName}">
          <span class="badge bg-info bg-opacity-10 text-info fw-semibold ms-2 align-middle" style="font-size: 0.9rem;">${fn:escapeXml(group.departmentName)}</span>
        </c:if>
      </h1>
      <p class="text-muted mb-0">${fn:escapeXml(group.course)} &mdash; ${group.academicYear}</p>
    </div>
    <div class="d-flex gap-2">
      <div class="dropdown">
        <button class="btn btn-success btn-sm px-3 dropdown-toggle" type="button" id="exportDropdown" data-bs-toggle="dropdown" aria-expanded="false">
          <i class="bi bi-file-earmark-spreadsheet me-1"></i> Export Excel
        </button>
        <ul class="dropdown-menu dropdown-menu-end shadow border-0" aria-labelledby="exportDropdown">
          <li>
            <a class="dropdown-item py-2" href="${pageContext.request.contextPath}/export/group?groupId=${group.id}&type=points">
              <i class="bi bi-bar-chart-line me-2 text-primary"></i> Student Points Summary
            </a>
          </li>
          <li><hr class="dropdown-divider"></li>
          <li>
            <a class="dropdown-item py-2" href="${pageContext.request.contextPath}/export/group?groupId=${group.id}&type=rejected">
              <i class="bi bi-x-circle me-2 text-danger"></i> Rejected Achievements
            </a>
          </li>
        </ul>
      </div>
      <button type="button" class="btn btn-outline-danger btn-sm" data-bs-toggle="modal" data-bs-target="#deleteGroupModal">
        <i class="bi bi-trash me-1"></i> Delete Group
      </button>
      <a href="${pageContext.request.contextPath}/admin/groups" class="btn btn-outline-secondary btn-sm">
        <i class="bi bi-arrow-left me-1"></i> Back to Groups
      </a>
    </div>
  </div>

  <!-- Success Messages -->
  <c:if test="${not empty param.success}">
    <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill me-2"></i>Operation completed successfully.
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  </c:if>

  <div class="row g-4">
    <!-- Left Column: Students -->
    <div class="col-lg-8">
      <!-- Current Members -->
      <div class="card border-0 shadow-sm mb-4" style="border-radius: var(--cb-radius);">
        <div class="card-header bg-white border-bottom-0 pt-3 pb-0 px-4 d-flex justify-content-between align-items-center flex-wrap gap-2">
          <h5 class="fw-bold mb-0"><i class="bi bi-people me-2 text-primary"></i>Members <span class="badge bg-primary bg-opacity-10 text-primary ms-1">${members.size()}</span></h5>
          <div class="input-group input-group-sm" style="width: 250px;">
            <span class="input-group-text bg-light border-end-0"><i class="bi bi-search text-muted"></i></span>
            <input type="text" id="memberSearch" class="form-control border-start-0 ps-0" placeholder="Search by name, adm no..." onkeyup="filterMembers()">
          </div>
        </div>
        <div class="card-body p-0">
          <div class="table-responsive">
            <table class="table table-hover align-middle mb-0" style="font-size: 0.85rem;">
              <thead class="table-light">
                <tr>
                  <th class="py-2 px-3 fw-semibold text-muted">Name</th>
                  <th class="py-2 px-3 fw-semibold text-muted">Email</th>
                  <th class="py-2 px-3 fw-semibold text-muted">Adm No.</th>
                  <th class="py-2 px-3 fw-semibold text-muted">Reg No.</th>
                  <th class="py-2 px-3 fw-semibold text-muted">Department</th>
                  <th class="py-2 px-3 fw-semibold text-muted text-end">Remove</th>
                </tr>
              </thead>
              <tbody>
                <c:forEach var="m" items="${members}">
                  <tr>
                    <td class="px-3 py-2 fw-semibold text-dark member-name">${fn:escapeXml(m.name)}</td>
                    <td class="px-3 py-2 text-muted">${fn:escapeXml(m.email)}</td>
                    <td class="px-3 py-2 text-muted member-admission">${fn:escapeXml(not empty m.admissionNumber ? m.admissionNumber : '-')}</td>
                    <td class="px-3 py-2 text-muted member-register">${fn:escapeXml(not empty m.registerNumber ? m.registerNumber : '-')}</td>
                    <td class="px-3 py-2 text-muted">${fn:escapeXml(not empty m.departmentName ? m.departmentName : '')}</td>
                    <td class="px-3 py-2 text-end">
                      <form action="${pageContext.request.contextPath}/admin/groups" method="POST" class="d-inline">
                        <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                        <input type="hidden" name="action" value="removeStudent">
                        <input type="hidden" name="groupId" value="${group.id}">
                        <input type="hidden" name="userId" value="${m.id}">
                        <button type="button" class="btn btn-sm btn-outline-danger" data-bs-toggle="modal" data-bs-target="#removeStudentModal${m.id}"><i class="bi bi-person-dash"></i></button>

                        <!-- Remove Student Confirmation Modal -->
                        <div class="modal fade text-start" id="removeStudentModal${m.id}" tabindex="-1" aria-hidden="true">
                            <div class="modal-dialog modal-dialog-centered">
                                <div class="modal-content border-0 shadow">
                                    <div class="modal-header border-bottom-0 pb-0">
                                        <h5 class="modal-title fw-bold text-danger">
                                            <i class="bi bi-person-dash me-2"></i> Remove Student
                                        </h5>
                                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                    </div>
                                    <div class="modal-body text-wrap text-start text-dark" style="white-space: normal;">
                                        <p>Are you sure you want to remove <strong>"<c:out value="${m.name}" />"</strong> from this group?</p>
                                    </div>
                                    <div class="modal-footer border-top-0 pt-0">
                                        <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancel</button>
                                        <button type="submit" class="btn btn-danger">Yes, Remove</button>
                                    </div>
                                </div>
                            </div>
                        </div>
                      </form>
                    </td>
                  </tr>
                </c:forEach>
                <c:if test="${empty members}">
                  <tr><td colspan="6" class="text-center py-4 text-muted">No students assigned yet.</td></tr>
                </c:if>
              </tbody>
            </table>
          </div>
        </div>
      </div>

      <!-- Add Students -->
      <c:if test="${not empty unassigned}">
        <div class="card border-0 shadow-sm" style="border-radius: var(--cb-radius);">
          <div class="card-header bg-white border-bottom-0 pt-3 pb-0 px-4 d-flex justify-content-between align-items-center flex-wrap gap-2">
            <h5 class="fw-bold mb-0"><i class="bi bi-person-plus me-2 text-success"></i>Add Students <span class="badge bg-warning bg-opacity-10 text-warning ms-1">${unassigned.size()} unassigned</span></h5>
            <div class="input-group input-group-sm" style="width: 250px;">
              <span class="input-group-text bg-light border-end-0"><i class="bi bi-search text-muted"></i></span>
              <input type="text" id="studentSearch" class="form-control border-start-0 ps-0" placeholder="Search name, adm, reg no..." onkeyup="filterStudents()">
            </div>
          </div>
          <div class="card-body p-0">
            <form action="${pageContext.request.contextPath}/admin/groups" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
              <input type="hidden" name="action" value="addStudents">
              <input type="hidden" name="groupId" value="${group.id}">
              <div class="table-responsive" style="max-height: 400px; overflow-y: auto;">
                <table class="table table-hover align-middle mb-0" style="font-size: 0.85rem;" id="unassignedStudentsTable">
                  <thead class="table-light position-sticky top-0" style="z-index: 1;">
                    <tr>
                      <th class="py-2 px-3" style="width: 36px;">
                        <input type="checkbox" id="selectAll" onclick="toggleAll(this)">
                      </th>
                      <th class="py-2 px-3 fw-semibold text-muted">Name</th>
                      <th class="py-2 px-3 fw-semibold text-muted">Email</th>
                      <th class="py-2 px-3 fw-semibold text-muted">Adm No.</th>
                      <th class="py-2 px-3 fw-semibold text-muted">Reg No.</th>
                      <th class="py-2 px-3 fw-semibold text-muted">Department</th>
                    </tr>
                  </thead>
                  <tbody>
                    <c:forEach var="u" items="${unassigned}">
                      <tr class="student-row">
                        <td class="px-3 py-2">
                          <input type="checkbox" name="studentIds" value="${u.id}" class="student-cb">
                        </td>
                        <td class="px-3 py-2 fw-semibold text-dark student-name">${fn:escapeXml(u.name)}</td>
                        <td class="px-3 py-2 text-muted">${fn:escapeXml(u.email)}</td>
                        <td class="px-3 py-2 text-muted student-admission">${fn:escapeXml(not empty u.admissionNumber ? u.admissionNumber : '-')}</td>
                        <td class="px-3 py-2 text-muted student-register">${fn:escapeXml(not empty u.registerNumber ? u.registerNumber : '-')}</td>
                        <td class="px-3 py-2 text-muted">${fn:escapeXml(not empty u.departmentName ? u.departmentName : '')}</td>
                      </tr>
                    </c:forEach>
                  </tbody>
                </table>
              </div>
              <div class="p-3 border-top">
                <button type="submit" class="btn btn-sm btn-success"><i class="bi bi-person-plus me-1"></i> Add Selected Students</button>
              </div>
            </form>
          </div>
        </div>
      </c:if>
    </div>

    <!-- Right Column: Teachers -->
    <div class="col-lg-4">
      <!-- Assigned Teachers -->
      <div class="card border-0 shadow-sm mb-4" style="border-radius: var(--cb-radius);">
        <div class="card-header bg-white border-bottom-0 pt-3 pb-0 px-4 d-flex justify-content-between align-items-center flex-wrap gap-2">
          <h5 class="fw-bold mb-0"><i class="bi bi-person-workspace me-2 text-warning"></i>Assigned Teachers</h5>
          <div class="input-group input-group-sm" style="width: 200px;">
            <span class="input-group-text bg-light border-end-0"><i class="bi bi-search text-muted"></i></span>
            <input type="text" id="teacherSearch" class="form-control border-start-0 ps-0" placeholder="Search name/email..." onkeyup="filterTeachers()">
          </div>
        </div>
        <div class="card-body" id="assignedTeachersList">
          <c:choose>
            <c:when test="${empty assignedTeachers}">
              <p class="text-muted text-center mb-0">No teachers assigned.</p>
            </c:when>
            <c:otherwise>
              <c:forEach var="t" items="${assignedTeachers}">
                <div class="d-flex justify-content-between align-items-center py-2 border-bottom teacher-row">
                  <div>
                    <div class="fw-semibold text-dark teacher-name">${fn:escapeXml(t.name)}</div>
                    <div class="small text-muted teacher-email">${fn:escapeXml(t.email)}</div>
                  </div>
                  <form action="${pageContext.request.contextPath}/admin/groups" method="POST" class="d-inline">
                    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                    <input type="hidden" name="action" value="unassignTeacher">
                    <input type="hidden" name="groupId" value="${group.id}">
                    <input type="hidden" name="teacherId" value="${t.id}">
                    <button type="button" class="btn btn-sm btn-outline-danger" data-bs-toggle="modal" data-bs-target="#unassignTeacherModal${t.id}"><i class="bi bi-x-lg"></i></button>

                    <!-- Unassign Teacher Confirmation Modal -->
                    <div class="modal fade text-start" id="unassignTeacherModal${t.id}" tabindex="-1" aria-hidden="true">
                        <div class="modal-dialog modal-dialog-centered">
                            <div class="modal-content border-0 shadow">
                                <div class="modal-header border-bottom-0 pb-0">
                                    <h5 class="modal-title fw-bold text-danger">
                                        <i class="bi bi-person-dash me-2"></i> Unassign Teacher
                                    </h5>
                                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                </div>
                                <div class="modal-body text-wrap text-start text-dark" style="white-space: normal;">
                                    <p>Are you sure you want to unassign <strong>"<c:out value="${t.name}" />"</strong> from this group?</p>
                                </div>
                                <div class="modal-footer border-top-0 pt-0">
                                    <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancel</button>
                                    <button type="submit" class="btn btn-danger">Yes, Unassign</button>
                                </div>
                            </div>
                        </div>
                    </div>
                  </form>
                </div>
              </c:forEach>
            </c:otherwise>
          </c:choose>
        </div>
      </div>

      <!-- Assign Teacher -->
      <c:if test="${not empty availableTeachers}">
        <div class="card border-0 shadow-sm" style="border-radius: var(--cb-radius);">
          <div class="card-header bg-white border-bottom-0 pt-3 pb-0 px-4">
            <h5 class="fw-bold mb-0"><i class="bi bi-person-plus me-2 text-success"></i>Assign Teacher</h5>
          </div>
          <div class="card-body">
            <form action="${pageContext.request.contextPath}/admin/groups" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
              <input type="hidden" name="action" value="assignTeacher">
              <input type="hidden" name="groupId" value="${group.id}">
              <div class="mb-3">
                <select name="teacherId" class="form-select" required>
                  <option value="">Select a teacher...</option>
                  <c:forEach var="t" items="${availableTeachers}">
                    <option value="${t.id}">${fn:escapeXml(t.name)} (${fn:escapeXml(t.email)})</option>
                  </c:forEach>
                </select>
              </div>
              <button type="submit" class="btn btn-sm btn-success w-100"><i class="bi bi-person-plus me-1"></i> Assign</button>
            </form>
          </div>
        </div>
      </c:if>
    </div>
  </div>

  <!-- Delete Confirmation Modal -->
  <div class="modal fade text-start" id="deleteGroupModal" tabindex="-1" aria-labelledby="deleteGroupModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
      <div class="modal-content border-0 shadow">
        <div class="modal-header border-bottom-0 pb-0">
          <h5 class="modal-title fw-bold text-danger" id="deleteGroupModalLabel">
            <i class="bi bi-exclamation-triangle-fill me-2"></i> Delete Student Group
          </h5>
          <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
        </div>
        <div class="modal-body">
          Are you sure you want to delete the student group <strong>"${fn:escapeXml(group.groupName)}"</strong>?
          <br><br>
          <span class="text-muted small">All its assignments will also be permanently deleted. This action cannot be undone.</span>
        </div>
        <div class="modal-footer border-top-0 pt-0">
          <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancel</button>
          <form action="${pageContext.request.contextPath}/admin/groups" method="POST" class="d-inline">
            <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
            <input type="hidden" name="action" value="delete">
            <input type="hidden" name="groupId" value="${group.id}">
            <button type="submit" class="btn btn-danger">Yes, Delete It</button>
          </form>
        </div>
      </div>
    </div>
  </div>

</main>

<script>
function toggleAll(source) {
  var checkboxes = document.querySelectorAll('.student-cb');
  checkboxes.forEach(function(cb) { 
    var tr = cb.closest('tr');
    if (tr.style.display !== 'none') {
      cb.checked = source.checked; 
    } else {
      cb.checked = false;
    }
  });
}

function filterStudents() {
  var input = document.getElementById('studentSearch').value.toLowerCase();
  var rows = document.querySelectorAll('#unassignedStudentsTable tbody tr.student-row');
  
  rows.forEach(function(row) {
    var name = row.querySelector('.student-name').textContent.toLowerCase();
    var admission = row.querySelector('.student-admission').textContent.toLowerCase();
    var register = row.querySelector('.student-register').textContent.toLowerCase();
    
    if (name.includes(input) || admission.includes(input) || register.includes(input)) {
      row.style.display = '';
    } else {
      row.style.display = 'none';
      var cb = row.querySelector('.student-cb');
      if (cb) cb.checked = false;
    }
  });
}

function filterMembers() {
  var input = document.getElementById('memberSearch').value.toLowerCase();
  var rows = document.querySelectorAll('.card-body table tbody tr');
  // Avoid matching the "No students assigned" row
  if (rows.length === 1 && rows[0].querySelector('td').colSpan === 6) return;

  rows.forEach(function(row) {
    if (!row.querySelector('.member-name')) return;
    var name = row.querySelector('.member-name').textContent.toLowerCase();
    var admission = row.querySelector('.member-admission').textContent.toLowerCase();
    var register = row.querySelector('.member-register').textContent.toLowerCase();

    if (name.includes(input) || admission.includes(input) || register.includes(input)) {
      row.style.display = '';
    } else {
      row.style.display = 'none';
    }
  });
}

function filterTeachers() {
  var input = document.getElementById('teacherSearch').value.toLowerCase();
  var rows = document.querySelectorAll('.teacher-row');

  rows.forEach(function(row) {
    var name = row.querySelector('.teacher-name').textContent.toLowerCase();
    var email = row.querySelector('.teacher-email').textContent.toLowerCase();

    if (name.includes(input) || email.includes(input)) {
      row.style.display = 'flex'; // It's a d-flex container
    } else {
      row.style.display = 'none';
    }
  });
}
</script>

<jsp:include page="includes/footer.jsp" />
