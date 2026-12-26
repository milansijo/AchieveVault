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
          <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/superadmin/dashboard" class="text-decoration-none">Super Admin</a></li>
          <li class="breadcrumb-item active" aria-current="page">User Management</li>
        </ol>
      </nav>
      <h1 class="h2 fw-bold" style="color: var(--cb-dark);">
        <i class="bi bi-person-gear me-2" style="color: #7c3aed;"></i>User Management
      </h1>
    </div>
    <div class="d-flex gap-2">
      <a href="${pageContext.request.contextPath}/superadmin/users?action=create&role=academic_admin" class="btn btn-success btn-sm px-3">
        <i class="bi bi-person-plus me-1"></i> Create Academic Admin
      </a>
    </div>
  </div>

  <!-- Success Messages -->

  <c:if test="${param.success == 'deactivated'}">
    <div class="alert alert-warning alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill me-2"></i>User has been <strong>deactivated</strong>.
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
  </c:if>
  <c:if test="${param.error == 'updateFailed'}">
    <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-exclamation-triangle-fill me-2"></i>Update failed. The email address might already be in use.
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
  </c:if>
  <c:if test="${param.success == 'activated'}">
    <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill me-2"></i>User has been <strong>activated</strong>.
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
  </c:if>
  <c:if test="${param.success == 'passwordReset'}">
    <div class="alert alert-info alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill me-2"></i>Password has been <strong>reset</strong> successfully.
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
  </c:if>
  <c:if test="${param.success == 'adminEdited'}">
    <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill me-2"></i>Admin profile updated successfully!
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
  </c:if>
  <c:if test="${param.success == 'deleted'}">
    <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill me-2"></i>User account has been <strong>permanently deleted</strong>.
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
  </c:if>
  <c:if test="${param.error == 'deleteFailed'}">
    <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-exclamation-triangle-fill me-2"></i>Could not delete user account.
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
  </c:if>

  <!-- Institution Filter -->
  <div class="card border-0 shadow-sm mb-3 p-3" style="border-radius: var(--cb-radius);">
    <div class="row align-items-center">
      <div class="col-auto">
        <label for="institutionFilter" class="form-label mb-0 fw-semibold small text-muted">
          <i class="bi bi-funnel me-1"></i>Filter by Institution
        </label>
      </div>
      <div class="col-md-5 col-lg-4">
        <select id="institutionFilter" class="form-select form-select-sm">
          <option value="">All Institutions</option>
          <c:forEach var="inst" items="${institutionList}">
            <option value="${fn:escapeXml(inst.name)}">${fn:escapeXml(inst.name)}</option>
          </c:forEach>
        </select>
      </div>
      <div class="col-auto">
        <span id="filterResultCount" class="badge bg-primary bg-opacity-10 text-primary small fw-semibold" style="display: none;">
        </span>
      </div>
    </div>
  </div>

  <!-- Tabs -->
  <ul class="nav nav-tabs mb-3" id="userTabs" role="tablist">
    <li class="nav-item" role="presentation">
      <button class="nav-link active fw-semibold" id="teachers-tab" data-bs-toggle="tab" data-bs-target="#teachers" type="button" role="tab">
        <i class="bi bi-person-workspace me-1"></i> Teachers <span class="badge bg-primary bg-opacity-10 text-primary ms-1" id="teachersCount">${teachers.size()}</span>
      </button>
    </li>
    <li class="nav-item" role="presentation">
      <button class="nav-link fw-semibold" id="admins-tab" data-bs-toggle="tab" data-bs-target="#admins" type="button" role="tab">
        <i class="bi bi-shield-check me-1"></i> Academic Admins <span class="badge bg-success bg-opacity-10 text-success ms-1" id="adminsCount">${admins.size()}</span>
      </button>
    </li>
    <li class="nav-item" role="presentation">
      <button class="nav-link fw-semibold" id="students-tab" data-bs-toggle="tab" data-bs-target="#students" type="button" role="tab">
        <i class="bi bi-mortarboard me-1"></i> Students <span class="badge bg-info bg-opacity-10 text-info ms-1" id="studentsCount">${students.size()}</span>
      </button>
    </li>
  </ul>

  <div class="tab-content">
    <!-- Teachers Tab -->
    <div class="tab-pane fade show active" id="teachers" role="tabpanel">
      <div class="card border-0 shadow-sm" style="border-radius: var(--cb-radius);">
        <div class="card-body p-0">
          <div class="table-responsive">
            <table class="table table-hover align-middle mb-0 filterable-table" style="font-size: 0.95rem;">
              <thead class="table-light">
                <tr>
                  <th class="py-3 px-4 fw-semibold text-muted">Name</th>
                  <th class="py-3 px-4 fw-semibold text-muted">Email</th>
                  <th class="py-3 px-4 fw-semibold text-muted">Department</th>
                  <th class="py-3 px-4 fw-semibold text-muted">Institution</th>
                  <th class="py-3 px-4 fw-semibold text-muted text-end">Actions</th>
                </tr>
              </thead>
              <tbody>
                <c:forEach var="t" items="${teachers}">
                  <tr data-institution="${fn:escapeXml(t.institution)}">
                    <td class="px-4 py-3 fw-semibold text-dark">${fn:escapeXml(t.name)}</td>
                    <td class="px-4 py-3 text-muted">${fn:escapeXml(t.email)}</td>
                    <td class="px-4 py-3 text-muted">${fn:escapeXml(not empty t.departmentName ? t.departmentName : '')}</td>
                    <td class="px-4 py-3">
                      <span class="d-flex align-items-center gap-1">
                        <i class="bi bi-building text-muted small"></i>
                        ${fn:escapeXml(not empty t.institution ? t.institution : '—')}
                      </span>
                    </td>
                    <td class="px-4 py-3 text-end text-nowrap">
                      <button type="button" class="btn btn-sm btn-outline-primary me-1" data-bs-toggle="modal" data-bs-target="#resetPasswordModal" data-arg0="${fn:escapeXml(t.name)}" onclick="prepareResetPassword('${t.id}', this.dataset.arg0)">
                          <i class="bi bi-key me-1"></i>Reset Password
                      </button>
                      <c:choose>
                        <c:when test="${t.active}">
                          <form action="${pageContext.request.contextPath}/superadmin/users" method="POST" class="d-inline">
                            <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                            <input type="hidden" name="action" value="deactivate">
                            <input type="hidden" name="userId" value="${t.id}">
                            <button type="button" class="btn btn-sm btn-outline-danger" data-bs-toggle="modal" data-bs-target="#deactivateTeacherModal${t.id}"><i class="bi bi-person-x me-1"></i>Deactivate</button>
                            
                            <!-- Deactivate Confirmation Modal -->
                            <div class="modal fade text-start" id="deactivateTeacherModal${t.id}" tabindex="-1" aria-hidden="true">
                                <div class="modal-dialog modal-dialog-centered">
                                    <div class="modal-content border-0 shadow">
                                        <div class="modal-header border-bottom-0 pb-0">
                                            <h5 class="modal-title fw-bold text-danger">
                                                <i class="bi bi-exclamation-triangle-fill me-2"></i> Deactivate Teacher
                                            </h5>
                                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                        </div>
                                        <div class="modal-body text-wrap text-start text-dark" style="white-space: normal;">
                                            <p>Are you sure you want to deactivate the teacher account for <strong>"<c:out value="${t.name}" />"</strong>?</p>
                                        </div>
                                        <div class="modal-footer border-top-0 pt-0">
                                            <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancel</button>
                                            <button type="submit" class="btn btn-danger">Yes, Deactivate</button>
                                        </div>
                                    </div>
                                </div>
                            </div>
                          </form>
                        </c:when>
                        <c:otherwise>
                          <form action="${pageContext.request.contextPath}/superadmin/users" method="POST" class="d-inline">
                            <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                            <input type="hidden" name="action" value="activate">
                            <input type="hidden" name="userId" value="${t.id}">
                            <button type="submit" class="btn btn-sm btn-outline-success"><i class="bi bi-person-check me-1"></i>Activate</button>
                          </form>
                        </c:otherwise>
                      </c:choose>
                      <form action="${pageContext.request.contextPath}/superadmin/users" method="POST" class="d-inline ms-1">
                        <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                        <input type="hidden" name="action" value="delete">
                        <input type="hidden" name="userId" value="${t.id}">
                        <button type="button" class="btn btn-sm btn-danger" data-bs-toggle="modal" data-bs-target="#deleteTeacherModal${t.id}" title="Delete Teacher"><i class="bi bi-trash"></i></button>
                        <div class="modal fade text-start" id="deleteTeacherModal${t.id}" tabindex="-1" aria-hidden="true">
                          <div class="modal-dialog modal-dialog-centered">
                            <div class="modal-content border-0 shadow">
                              <div class="modal-header border-bottom-0 pb-0">
                                <h5 class="modal-title fw-bold text-danger"><i class="bi bi-exclamation-triangle-fill me-2"></i> Delete Teacher</h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                              </div>
                              <div class="modal-body text-wrap text-start text-dark" style="white-space: normal;">
                                <p>Permanently delete teacher <strong>"<c:out value="${t.name}" />"</strong>? This cannot be undone.</p>
                              </div>
                              <div class="modal-footer border-top-0 pt-0">
                                <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancel</button>
                                <button type="submit" class="btn btn-danger">Yes, Delete</button>
                              </div>
                            </div>
                          </div>
                        </div>
                      </form>
                    </td>
                  </tr>
                </c:forEach>
                <c:if test="${empty teachers}">
                  <tr class="empty-row"><td colspan="5" class="text-center py-4 text-muted">No teachers found. <a href="${pageContext.request.contextPath}/superadmin/users?action=create&role=teacher">Create one</a>.</td></tr>
                </c:if>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>

    <!-- Admins Tab -->
    <div class="tab-pane fade" id="admins" role="tabpanel">
      <div class="card border-0 shadow-sm" style="border-radius: var(--cb-radius);">
        <div class="card-body p-0">
          <div class="table-responsive">
            <table class="table table-hover align-middle mb-0 filterable-table" style="font-size: 0.95rem;">
              <thead class="table-light">
                <tr>
                  <th class="py-3 px-4 fw-semibold text-muted">Name</th>
                  <th class="py-3 px-4 fw-semibold text-muted">Email</th>
                  <th class="py-3 px-4 fw-semibold text-muted">Institution</th>
                  <th class="py-3 px-4 fw-semibold text-muted text-end">Actions</th>
                </tr>
              </thead>
              <tbody>
                <c:forEach var="a" items="${admins}">
                  <tr data-institution="${fn:escapeXml(a.institution)}">
                    <td class="px-4 py-3 fw-semibold text-dark">${fn:escapeXml(a.name)}</td>
                    <td class="px-4 py-3 text-muted">${fn:escapeXml(a.email)}</td>
                    <td class="px-4 py-3">
                      <span class="d-flex align-items-center gap-1">
                        <i class="bi bi-building text-muted small"></i>
                        ${fn:escapeXml(not empty a.institution ? a.institution : '—')}
                      </span>
                    </td>
                    <td class="px-4 py-3 text-end text-nowrap">
                      <button type="button" class="btn btn-sm btn-outline-primary me-1" data-bs-toggle="modal" data-bs-target="#editAdminModal" data-arg0="${fn:escapeXml(a.name)}" data-arg1="${fn:escapeXml(a.email)}" data-arg2="${fn:escapeXml(a.institution)}" onclick="prepareEditAdmin('${a.id}', this.dataset.arg0, this.dataset.arg1, this.dataset.arg2)">
                          <i class="bi bi-pencil me-1"></i>Edit
                      </button>
                      <button type="button" class="btn btn-sm btn-outline-secondary me-1" data-bs-toggle="modal" data-bs-target="#resetPasswordModal" data-arg0="${fn:escapeXml(a.name)}" onclick="prepareResetPassword('${a.id}', this.dataset.arg0)">
                          <i class="bi bi-key me-1"></i>Reset Password
                      </button>
                      <c:choose>
                        <c:when test="${a.active}">
                          <form action="${pageContext.request.contextPath}/superadmin/users" method="POST" class="d-inline">
                            <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                            <input type="hidden" name="action" value="deactivate">
                            <input type="hidden" name="userId" value="${a.id}">
                            <button type="button" class="btn btn-sm btn-outline-danger" data-bs-toggle="modal" data-bs-target="#deactivateAdminModal${a.id}"><i class="bi bi-person-x me-1"></i>Deactivate</button>
                            
                            <!-- Deactivate Confirmation Modal -->
                            <div class="modal fade text-start" id="deactivateAdminModal${a.id}" tabindex="-1" aria-hidden="true">
                                <div class="modal-dialog modal-dialog-centered">
                                    <div class="modal-content border-0 shadow">
                                        <div class="modal-header border-bottom-0 pb-0">
                                            <h5 class="modal-title fw-bold text-danger">
                                                <i class="bi bi-exclamation-triangle-fill me-2"></i> Deactivate Admin
                                            </h5>
                                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                        </div>
                                        <div class="modal-body text-wrap text-start text-dark" style="white-space: normal;">
                                            <p>Are you sure you want to deactivate the admin account for <strong>"<c:out value="${a.name}" />"</strong>?</p>
                                        </div>
                                        <div class="modal-footer border-top-0 pt-0">
                                            <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancel</button>
                                            <button type="submit" class="btn btn-danger">Yes, Deactivate</button>
                                        </div>
                                    </div>
                                </div>
                            </div>
                          </form>
                        </c:when>
                        <c:otherwise>
                          <form action="${pageContext.request.contextPath}/superadmin/users" method="POST" class="d-inline">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                            <input type="hidden" name="action" value="activate">
                            <input type="hidden" name="userId" value="${a.id}">
                            <button type="submit" class="btn btn-sm btn-outline-success"><i class="bi bi-person-check me-1"></i>Activate</button>
                          </form>
                        </c:otherwise>
                      </c:choose>
                      <form action="${pageContext.request.contextPath}/superadmin/users" method="POST" class="d-inline ms-1">
                        <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                        <input type="hidden" name="action" value="delete">
                        <input type="hidden" name="userId" value="${a.id}">
                        <button type="button" class="btn btn-sm btn-danger" data-bs-toggle="modal" data-bs-target="#deleteAdminModal${a.id}" title="Delete Admin"><i class="bi bi-trash"></i></button>
                        <div class="modal fade text-start" id="deleteAdminModal${a.id}" tabindex="-1" aria-hidden="true">
                          <div class="modal-dialog modal-dialog-centered">
                            <div class="modal-content border-0 shadow">
                              <div class="modal-header border-bottom-0 pb-0">
                                <h5 class="modal-title fw-bold text-danger"><i class="bi bi-exclamation-triangle-fill me-2"></i> Delete Academic Admin</h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                              </div>
                              <div class="modal-body text-wrap text-start text-dark" style="white-space: normal;">
                                <p>Permanently delete academic admin <strong>"<c:out value="${a.name}" />"</strong>? This cannot be undone.</p>
                              </div>
                              <div class="modal-footer border-top-0 pt-0">
                                <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancel</button>
                                <button type="submit" class="btn btn-danger">Yes, Delete</button>
                              </div>
                            </div>
                          </div>
                        </div>
                      </form>
                    </td>
                  </tr>
                </c:forEach>
                <c:if test="${empty admins}">
                  <tr class="empty-row"><td colspan="5" class="text-center py-4 text-muted">No academic admins found. <a href="${pageContext.request.contextPath}/superadmin/users?action=create&role=academic_admin">Create one</a>.</td></tr>
                </c:if>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>

    <!-- Students Tab -->
    <div class="tab-pane fade" id="students" role="tabpanel">
      <div class="card border-0 shadow-sm" style="border-radius: var(--cb-radius);">
        <div class="card-body p-0">
          <div class="table-responsive">
            <table class="table table-hover align-middle mb-0 filterable-table" style="font-size: 0.95rem;">
              <thead class="table-light">
                <tr>
                  <th class="py-3 px-4 fw-semibold text-muted">Name</th>
                  <th class="py-3 px-4 fw-semibold text-muted">Email</th>
                  <th class="py-3 px-4 fw-semibold text-muted">Department</th>
                  <th class="py-3 px-4 fw-semibold text-muted">Institution</th>
                  <th class="py-3 px-4 fw-semibold text-muted text-end">Actions</th>
                </tr>
              </thead>
              <tbody>
                <c:forEach var="s" items="${students}">
                  <tr data-institution="${fn:escapeXml(s.institution)}">
                    <td class="px-4 py-3 fw-semibold text-dark">${fn:escapeXml(s.name)}</td>
                    <td class="px-4 py-3 text-muted">${fn:escapeXml(s.email)}</td>
                    <td class="px-4 py-3 text-muted">${fn:escapeXml(not empty s.departmentName ? s.departmentName : '')}</td>
                    <td class="px-4 py-3">
                      <span class="d-flex align-items-center gap-1">
                        <i class="bi bi-building text-muted small"></i>
                        ${fn:escapeXml(not empty s.institution ? s.institution : '—')}
                      </span>
                    </td>
                    <td class="px-4 py-3 text-end text-nowrap">
                      <button type="button" class="btn btn-sm btn-outline-primary" data-bs-toggle="modal" data-bs-target="#resetPasswordModal" data-arg0="${fn:escapeXml(s.name)}" onclick="prepareResetPassword('${s.id}', this.dataset.arg0)">
                          <i class="bi bi-key me-1"></i>Reset Password
                      </button>
                      <form action="${pageContext.request.contextPath}/superadmin/users" method="POST" class="d-inline ms-1">
                        <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                        <input type="hidden" name="action" value="delete">
                        <input type="hidden" name="userId" value="${s.id}">
                        <button type="button" class="btn btn-sm btn-danger" data-bs-toggle="modal" data-bs-target="#deleteStudentModal${s.id}" title="Delete Student"><i class="bi bi-trash"></i></button>
                        <div class="modal fade text-start" id="deleteStudentModal${s.id}" tabindex="-1" aria-hidden="true">
                          <div class="modal-dialog modal-dialog-centered">
                            <div class="modal-content border-0 shadow">
                              <div class="modal-header border-bottom-0 pb-0">
                                <h5 class="modal-title fw-bold text-danger"><i class="bi bi-exclamation-triangle-fill me-2"></i> Delete Student</h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                              </div>
                              <div class="modal-body text-wrap text-start text-dark" style="white-space: normal;">
                                <p>Permanently delete student <strong>"<c:out value="${s.name}" />"</strong>? This cannot be undone.</p>
                              </div>
                              <div class="modal-footer border-top-0 pt-0">
                                <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancel</button>
                                <button type="submit" class="btn btn-danger">Yes, Delete</button>
                              </div>
                            </div>
                          </div>
                        </div>
                      </form>
                    </td>
                  </tr>
                </c:forEach>
                <c:if test="${empty students}">
                  <tr class="empty-row"><td colspan="5" class="text-center py-4 text-muted">No students registered yet. <a href="${pageContext.request.contextPath}/superadmin/users?action=create&role=user">Create one</a>.</td></tr>
                </c:if>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  </div>

</main>

<!-- Choices.js for searchable dropdown -->
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/choices.js@10.2.0/public/assets/styles/choices.min.css">
<script src="https://cdn.jsdelivr.net/npm/choices.js@10.2.0/public/assets/scripts/choices.min.js"></script>

<script>
(function() {
  'use strict';

  // Initialize searchable dropdown
  var filterSelect = document.getElementById('institutionFilter');
  var choicesInstance = new Choices(filterSelect, {
    searchEnabled: true,
    searchPlaceholderValue: 'Type to search institutions...',
    itemSelectText: '',
    allowHTML: false,
    shouldSort: false,
    placeholderValue: 'All Institutions',
    removeItemButton: true
  });

  // Tab badge count elements
  var countEls = {
    teachers: document.getElementById('teachersCount'),
    admins: document.getElementById('adminsCount'),
    students: document.getElementById('studentsCount')
  };

  // Filter all tables when dropdown changes
  filterSelect.addEventListener('change', function() {
    var selectedInstitution = filterSelect.value;
    applyFilter(selectedInstitution);
  });

  function applyFilter(institution) {
    var tables = document.querySelectorAll('.filterable-table');

    tables.forEach(function(table) {
      var tbody = table.querySelector('tbody');
      var rows = tbody.querySelectorAll('tr[data-institution]');
      var emptyRows = tbody.querySelectorAll('tr.empty-row');
      var visibleCount = 0;

      rows.forEach(function(row) {
        if (!institution || institution === '') {
          // No filter — show all
          row.style.display = '';
          visibleCount++;
        } else {
          var rowInst = row.getAttribute('data-institution') || '';
          if (rowInst === institution) {
            row.style.display = '';
            visibleCount++;
          } else {
            row.style.display = 'none';
          }
        }
      });

      // Show/hide "no results" row
      emptyRows.forEach(function(er) { er.style.display = 'none'; });

      // If filtering is active and no rows match, show a "no results" message
      var noResultsRow = tbody.querySelector('tr.no-filter-results');
      if (noResultsRow) noResultsRow.remove();

      if (institution && visibleCount === 0) {
        var colCount = table.querySelector('thead tr').children.length;
        var tr = document.createElement('tr');
        tr.className = 'no-filter-results';
        tr.innerHTML = '<td colspan="' + colCount + '" class="text-center py-4 text-muted">' +
                        '<i class="bi bi-funnel me-1"></i>No users found for <strong>' + escapeHtml(institution) + '</strong>.</td>';
        tbody.appendChild(tr);
      }

      // If no filter and original rows exist but are truly empty, show original empty rows
      if (!institution && rows.length === 0) {
        emptyRows.forEach(function(er) { er.style.display = ''; });
      }
    });

    // Update tab badge counts
    updateTabCounts(institution);

    // Update filter result badge
    var filterBadge = document.getElementById('filterResultCount');
    if (institution) {
      var totalVisible = 0;
      document.querySelectorAll('.filterable-table').forEach(function(t) {
        totalVisible += t.querySelectorAll('tbody tr[data-institution="' + CSS.escape(institution) + '"]').length;
      });
      filterBadge.textContent = totalVisible + ' user' + (totalVisible !== 1 ? 's' : '') + ' at ' + institution;
      filterBadge.style.display = 'inline';
    } else {
      filterBadge.style.display = 'none';
    }
  }

  function updateTabCounts(institution) {
    var tabPanes = {
      teachers: document.querySelector('#teachers .filterable-table tbody'),
      admins: document.querySelector('#admins .filterable-table tbody'),
      students: document.querySelector('#students .filterable-table tbody')
    };

    for (var key in tabPanes) {
      var tbody = tabPanes[key];
      if (!tbody) continue;
      var count;
      if (!institution || institution === '') {
        count = tbody.querySelectorAll('tr[data-institution]').length;
      } else {
        count = tbody.querySelectorAll('tr[data-institution="' + CSS.escape(institution) + '"]').length;
      }
      if (countEls[key]) {
        countEls[key].textContent = count;
      }
    }
  }

  function escapeHtml(text) {
    var div = document.createElement('div');
    div.appendChild(document.createTextNode(text));
    return div.innerHTML;
  }
})();

function prepareResetPassword(userId, userName) {
    document.getElementById('resetUserId').value = userId;
    document.getElementById('resetUserName').textContent = userName;
    
    // Clear previous values and validation states
    var newPwd = document.getElementById('newPassword');
    var confPwd = document.getElementById('confirmNewPassword');
    newPwd.value = '';
    confPwd.value = '';
    newPwd.classList.remove('is-valid', 'is-invalid');
    confPwd.classList.remove('is-valid', 'is-invalid');
    
    var feedbacks = document.querySelectorAll('#resetPasswordModal .password-validation-feedback');
    feedbacks.forEach(function(f) {
        f.textContent = '';
        f.className = 'password-validation-feedback';
    });
}

function prepareEditAdmin(id, name, email, institution) {
    document.getElementById('editAdminId').value = id;
    document.getElementById('editAdminName').value = name;
    document.getElementById('editAdminEmail').value = email;
    
    var instSelect = document.getElementById('editAdminInstitution');
    instSelect.value = institution;
}
</script>

<!-- Reset Password Modal -->
<div class="modal fade" id="resetPasswordModal" tabindex="-1" aria-labelledby="resetPasswordModalLabel" aria-hidden="true">
  <div class="modal-dialog">
    <div class="modal-content border-0 shadow" style="border-radius: var(--cb-radius);">
      <div class="modal-header border-bottom-0 pb-0">
        <h5 class="modal-title fw-bold" id="resetPasswordModalLabel">Reset Password</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>
      <form action="${pageContext.request.contextPath}/superadmin/users" method="POST" id="resetPasswordForm">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
        <input type="hidden" name="action" value="resetPassword">
        <input type="hidden" name="userId" id="resetUserId">
        <div class="modal-body">
          <p class="text-muted small mb-3">Set a new password for <strong id="resetUserName"></strong>.</p>
          
          <div class="mb-3">
            <label for="newPassword" class="form-label fw-medium">New Password</label>
            <div class="password-field-wrapper" data-validate="true" data-min-length="6">
              <div class="input-group">
                <input type="password" class="form-control" id="newPassword" name="newPassword" required minlength="6">
                <button type="button" class="password-toggle-btn input-group-text bg-white text-muted" data-target="newPassword">
                  <i class="bi bi-eye"></i>
                </button>
              </div>
            </div>
          </div>
          
          <div class="mb-3">
            <label for="confirmNewPassword" class="form-label fw-medium">Confirm New Password</label>
            <div class="password-field-wrapper" data-validate="true" data-min-length="6" data-match-target="newPassword">
              <div class="input-group">
                <input type="password" class="form-control" id="confirmNewPassword" name="confirmNewPassword" required minlength="6">
                <button type="button" class="password-toggle-btn input-group-text bg-white text-muted" data-target="confirmNewPassword">
                  <i class="bi bi-eye"></i>
                </button>
              </div>
            </div>
          </div>

        </div>
        <div class="modal-footer border-top-0 pt-0">
          <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button>
          <button type="submit" class="btn btn-primary" id="resetSubmitBtn">Save Password</button>
        </div>
      </form>
    </div>
  </div>
</div>

<!-- Edit Admin Modal -->
<div class="modal fade" id="editAdminModal" tabindex="-1" aria-labelledby="editAdminModalLabel" aria-hidden="true">
  <div class="modal-dialog">
    <div class="modal-content border-0 shadow" style="border-radius: var(--cb-radius);">
      <div class="modal-header border-bottom-0 pb-0">
        <h5 class="modal-title fw-bold" id="editAdminModalLabel">Edit Academic Admin</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>
      <form action="${pageContext.request.contextPath}/superadmin/users" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
        <input type="hidden" name="action" value="editAdmin">
        <input type="hidden" name="userId" id="editAdminId">
        <div class="modal-body">
          <div class="mb-3">
            <label for="editAdminName" class="form-label fw-medium">Full Name</label>
            <input type="text" class="form-control" id="editAdminName" name="name" required>
          </div>
          <div class="mb-3">
            <label for="editAdminEmail" class="form-label fw-medium">Email Address</label>
            <input type="email" class="form-control" id="editAdminEmail" name="email" required>
          </div>
          <div class="mb-3">
            <label for="editAdminInstitution" class="form-label fw-medium">Institution</label>
            <select class="form-select" id="editAdminInstitution" name="institution" required>
              <c:forEach var="inst" items="${institutionList}">
                <option value="${fn:escapeXml(inst.name)}">${fn:escapeXml(inst.name)}</option>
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

<script src="${pageContext.request.contextPath}/js/password-utils.js"></script>

<jsp:include page="includes/footer.jsp" />
