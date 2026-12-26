<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<%@ taglib uri="jakarta.tags.fmt" prefix="fmt" %>
<jsp:include page="includes/header.jsp" />
<jsp:include page="includes/sidebar.jsp" />

<main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content pb-5">

  <!-- Breadcrumb & Title -->
  <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
    <div>
      <nav aria-label="breadcrumb">
        <ol class="breadcrumb mb-1 small text-muted">
          <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/dashboard" class="text-decoration-none">Dashboard</a></li>
          <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/admin/students" class="text-decoration-none">Students</a></li>
          <li class="breadcrumb-item active" aria-current="page">${fn:escapeXml(student.name)}</li>
        </ol>
      </nav>
      <h1 class="h2 fw-bold" style="color: var(--cb-dark);">
        <i class="bi bi-person-badge me-2" style="color: #6366f1;"></i>Student Profile
      </h1>
    </div>
    <div class="d-flex gap-2">
      <button type="button" class="btn btn-primary d-flex align-items-center gap-1" data-bs-toggle="modal" data-bs-target="#editStudentModal">
        <i class="bi bi-pencil"></i> Edit Profile
      </button>
      <a href="${pageContext.request.contextPath}/admin/students" class="btn btn-outline-secondary d-flex align-items-center gap-1">
        <i class="bi bi-arrow-left"></i> Back to Students
      </a>
    </div>
  </div>

  <!-- Success/Error Messages -->
  <c:if test="${param.success == 'profileUpdated'}">
    <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill me-2"></i>Student profile updated successfully!
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
  </c:if>
  <c:if test="${param.error == 'updateFailed'}">
    <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-exclamation-triangle-fill me-2"></i>Update failed. The email, admission number, or register number may already be in use by another student!
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
  </c:if>

  <div class="row g-4">

    <!-- Left Column: Profile Card -->
    <div class="col-lg-4">
      <div class="card border-0 shadow-sm overflow-hidden" style="border-radius: var(--cb-radius);">
        <!-- Gradient header strip -->
        <div style="height: 100px; background: linear-gradient(135deg, #6366f1 0%, #8b5cf6 50%, #a78bfa 100%);"></div>
        <div class="card-body text-center" style="margin-top: -50px;">
          <!-- Avatar -->
          <c:choose>
            <c:when test="${not empty student.avatar}">
              <img src="${pageContext.request.contextPath}/avatar/${student.avatar}" alt="Avatar"
                   class="rounded-circle border border-4 border-white shadow-sm"
                   style="width: 90px; height: 90px; object-fit: cover; background: #fff;">
            </c:when>
            <c:otherwise>
              <div class="rounded-circle border border-4 border-white shadow-sm d-flex align-items-center justify-content-center mx-auto"
                   style="width: 90px; height: 90px; background: linear-gradient(135deg, #6366f1, #8b5cf6); color: #fff; font-size: 2rem; font-weight: 700;">
                ${fn:escapeXml(student.name.substring(0,1).toUpperCase())}
              </div>
            </c:otherwise>
          </c:choose>

          <h4 class="fw-bold mt-3 mb-1" style="color: var(--cb-dark);">${fn:escapeXml(student.name)}</h4>
          <p class="text-muted mb-2 small">${fn:escapeXml(student.email)}</p>
          <c:choose>
            <c:when test="${student.active}">
              <span class="badge bg-success-subtle text-success border border-success-subtle rounded-pill px-3">Active</span>
            </c:when>
            <c:otherwise>
              <span class="badge bg-danger-subtle text-danger border border-danger-subtle rounded-pill px-3">Inactive</span>
            </c:otherwise>
          </c:choose>
        </div>

        <!-- Info List -->
        <div class="card-body border-top pt-3">
          <ul class="list-unstyled mb-0">
            <c:if test="${not empty student.institution}">
              <li class="d-flex align-items-start gap-2 mb-3">
                <i class="bi bi-building text-muted mt-1" style="font-size: 1rem;"></i>
                <div>
                  <div class="text-muted small fw-medium">Institution</div>
                  <div class="fw-semibold text-dark">${fn:escapeXml(student.institution)}</div>
                </div>
              </li>
            </c:if>
            <c:if test="${not empty student.department}">
              <li class="d-flex align-items-start gap-2 mb-3">
                <i class="bi bi-mortarboard text-muted mt-1" style="font-size: 1rem;"></i>
                <div>
                  <div class="text-muted small fw-medium">Department</div>
                  <div class="fw-semibold text-dark">${fn:escapeXml(student.departmentName)}</div>
                </div>
              </li>
            </c:if>
            <c:if test="${not empty student.admissionNumber}">
              <li class="d-flex align-items-start gap-2 mb-3">
                <i class="bi bi-hash text-muted mt-1" style="font-size: 1rem;"></i>
                <div>
                  <div class="text-muted small fw-medium">Admission Number</div>
                  <div class="fw-semibold text-dark">${fn:escapeXml(student.admissionNumber)}</div>
                </div>
              </li>
            </c:if>
            <c:if test="${not empty student.registerNumber}">
              <li class="d-flex align-items-start gap-2 mb-3">
                <i class="bi bi-card-text text-muted mt-1" style="font-size: 1rem;"></i>
                <div>
                  <div class="text-muted small fw-medium">Register Number</div>
                  <div class="fw-semibold text-dark">${fn:escapeXml(student.registerNumber)}</div>
                </div>
              </li>
            </c:if>
            <c:if test="${not empty studentCourse}">
              <li class="d-flex align-items-start gap-2 mb-3">
                <i class="bi bi-journal-bookmark text-muted mt-1" style="font-size: 1rem;"></i>
                <div>
                  <div class="text-muted small fw-medium">Course</div>
                  <div class="fw-semibold text-dark">${fn:escapeXml(studentCourse.name)}</div>
                </div>
              </li>
            </c:if>
            <c:if test="${not empty studentGroup}">
              <li class="d-flex align-items-start gap-2 mb-3">
                <i class="bi bi-people text-muted mt-1" style="font-size: 1rem;"></i>
                <div>
                  <div class="text-muted small fw-medium">Group</div>
                  <div class="fw-semibold text-dark">${fn:escapeXml(studentGroup.groupName)}</div>
                  <c:if test="${not empty student.departmentName}">
                    <span class="small text-muted">${fn:escapeXml(student.departmentName)}</span>
                  </c:if>
                  <c:if test="${not empty studentGroup.academicYear}">
                    <div class="text-muted small">${studentGroup.academicYear}</div>
                  </c:if>
                </div>
              </li>
            </c:if>
            <c:if test="${not empty student.createdAt}">
              <li class="d-flex align-items-start gap-2 mb-0">
                <i class="bi bi-calendar-event text-muted mt-1" style="font-size: 1rem;"></i>
                <div>
                  <div class="text-muted small fw-medium">Joined</div>
                  <div class="fw-semibold text-dark">
                    <fmt:formatDate value="${student.createdAt}" pattern="dd-MM-yyyy" />
                  </div>
                </div>
              </li>
            </c:if>
          </ul>
        </div>
      </div>
    </div>

    <!-- Right Column: Stats + Achievements -->
    <div class="col-lg-8">

      <!-- Stats Cards -->
      <div class="row g-3 mb-4">
        <div class="col-sm-6 col-xl-3">
          <div class="card border-0 shadow-sm h-100" style="border-radius: var(--cb-radius);">
            <div class="card-body d-flex align-items-center gap-3">
              <div class="rounded-3 d-flex align-items-center justify-content-center" style="width: 48px; height: 48px; background: rgba(99, 102, 241, 0.1); flex-shrink: 0;">
                <i class="bi bi-star-fill" style="color: #6366f1; font-size: 1.25rem;"></i>
              </div>
              <div>
                <div class="text-muted small fw-medium">Total Points</div>
                <div class="fs-4 fw-bold" style="color: #6366f1;">${totalPoints}</div>
              </div>
            </div>
          </div>
        </div>
        <div class="col-sm-6 col-xl-3">
          <div class="card border-0 shadow-sm h-100" style="border-radius: var(--cb-radius);">
            <div class="card-body d-flex align-items-center gap-3">
              <div class="rounded-3 d-flex align-items-center justify-content-center" style="width: 48px; height: 48px; background: rgba(16, 185, 129, 0.1); flex-shrink: 0;">
                <i class="bi bi-check-circle-fill" style="color: #10b981; font-size: 1.25rem;"></i>
              </div>
              <div>
                <div class="text-muted small fw-medium">Approved</div>
                <div class="fs-4 fw-bold" style="color: #10b981;">${approvedCount}</div>
              </div>
            </div>
          </div>
        </div>
        <div class="col-sm-6 col-xl-3">
          <div class="card border-0 shadow-sm h-100" style="border-radius: var(--cb-radius);">
            <div class="card-body d-flex align-items-center gap-3">
              <div class="rounded-3 d-flex align-items-center justify-content-center" style="width: 48px; height: 48px; background: rgba(245, 158, 11, 0.1); flex-shrink: 0;">
                <i class="bi bi-clock-fill" style="color: #f59e0b; font-size: 1.25rem;"></i>
              </div>
              <div>
                <div class="text-muted small fw-medium">Pending</div>
                <div class="fs-4 fw-bold" style="color: #f59e0b;">${pendingCount}</div>
              </div>
            </div>
          </div>
        </div>
        <div class="col-sm-6 col-xl-3">
          <div class="card border-0 shadow-sm h-100" style="border-radius: var(--cb-radius);">
            <div class="card-body d-flex align-items-center gap-3">
              <div class="rounded-3 d-flex align-items-center justify-content-center" style="width: 48px; height: 48px; background: rgba(239, 68, 68, 0.1); flex-shrink: 0;">
                <i class="bi bi-x-circle-fill" style="color: #ef4444; font-size: 1.25rem;"></i>
              </div>
              <div>
                <div class="text-muted small fw-medium">Rejected</div>
                <div class="fs-4 fw-bold" style="color: #ef4444;">${rejectedCount}</div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Achievements Table -->
      <div class="card border-0 shadow-sm" style="border-radius: var(--cb-radius);">
        <div class="card-header bg-white border-bottom-0 pt-3 pb-0 px-4 d-flex justify-content-between align-items-center">
          <h5 class="fw-bold mb-0" style="color: var(--cb-dark);">
            <i class="bi bi-trophy me-2" style="color: #f59e0b;"></i>Achievements
            <c:if test="${not empty achievements}">
              <span class="badge bg-primary bg-opacity-10 text-primary ms-2 fw-normal">${achievements.size()}</span>
            </c:if>
          </h5>
          <div>
              <select id="statusFilter" class="form-select form-select-sm" onchange="filterAchievements()">
                  <option value="all">All Statuses</option>
                  <option value="approved">Approved</option>
                  <option value="pending">Pending</option>
                  <option value="rejected">Rejected</option>
              </select>
          </div>
        </div>
        <div class="card-body p-0">
          <div class="table-responsive">
            <table class="table table-hover align-middle mb-0" style="font-size: 0.93rem;">
              <thead class="table-light">
                <tr>
                  <th class="py-3 px-4 fw-semibold text-muted">Title</th>
                  <th class="py-3 px-4 fw-semibold text-muted">Category</th>
                  <th class="py-3 px-4 fw-semibold text-muted">Certificate</th>
                  <th class="py-3 px-4 fw-semibold text-muted">Date</th>
                  <th class="py-3 px-4 fw-semibold text-muted text-center">Status</th>
                  <th class="py-3 px-4 fw-semibold text-muted text-end">Points</th>
                </tr>
              </thead>
              <script>
function filterAchievements() {
    const filter = document.getElementById('statusFilter').value.toLowerCase();
    const rows = document.querySelectorAll('.achievement-row');
    
    rows.forEach(row => {
        const status = row.getAttribute('data-status').toLowerCase();
        
        // Map verified to approved, forwarded to pending for display purposes
        let mappedStatus = status;
        if (status === 'verified') mappedStatus = 'approved';
        if (status === 'forwarded') mappedStatus = 'pending';
        
        if (filter === 'all' || mappedStatus === filter) {
            row.style.display = '';
        } else {
            row.style.display = 'none';
        }
    });
}
</script>
              <tbody>
                <c:choose>
                  <c:when test="${empty achievements}">
                    <tr>
                      <td colspan="5" class="text-center py-5">
                        <div class="text-muted">
                          <i class="bi bi-trophy fs-1 d-block mb-3 opacity-50"></i>
                          <h6 class="fw-semibold text-dark">No achievements yet</h6>
                          <p class="mb-0 small">This student has not submitted any achievements.</p>
                        </div>
                      </td>
                    </tr>
                  </c:when>
                  <c:otherwise>
                    <c:forEach var="ach" items="${achievements}">
                      <tr class="achievement-row" data-status="${ach.status}">
                        <td class="px-4 py-3">
                          <div class="fw-semibold text-dark">${fn:escapeXml(ach.title)}</div>
                          <c:if test="${not empty ach.description}">
                            <div class="text-muted small text-truncate" style="max-width: 250px;">${fn:escapeXml(ach.description)}</div>
                          </c:if>
                        </td>
                        <td class="px-4 py-3 text-muted">${fn:escapeXml(not empty ach.category ? ach.category.name : '—')}</td>
                        <td class="px-4 py-3">
                            <c:choose>
                                <c:when test="${not empty ach.fileName}">
                                    <div class="d-flex gap-2 align-items-center">
                                        <a href="${pageContext.request.contextPath}/files/certificate/${ach.id}/${fn:escapeXml(ach.fileName)}?mode=view" target="_blank" class="badge bg-success bg-opacity-10 text-success border border-success border-opacity-25 d-inline-flex align-items-center gap-1 text-decoration-none">
                                            <i class="bi bi-file-earmark-check"></i> View
                                        </a>
                                        <a href="${pageContext.request.contextPath}/files/certificate/${ach.id}/${fn:escapeXml(ach.fileName)}?mode=download" class="badge bg-primary bg-opacity-10 text-primary border border-primary border-opacity-25 d-inline-flex align-items-center gap-1 text-decoration-none" title="Download">
                                            <i class="bi bi-download"></i> DL
                                        </a>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <span class="text-muted small">—</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="px-4 py-3 text-muted small">${ach.formattedDate}</td>
                        <td class="px-4 py-3 text-center">
                          <c:choose>
                            <c:when test="${ach.status == 'approved'}">
                              <span class="badge bg-success-subtle text-success border border-success-subtle rounded-pill px-3">Approved</span>
                            </c:when>
                            <c:when test="${ach.status == 'forwarded'}">
                              <span class="badge bg-info-subtle text-info border border-info-subtle rounded-pill px-3">Forwarded</span>
                            </c:when>
                            <c:when test="${ach.status == 'pending'}">
                              <span class="badge bg-warning-subtle text-warning border border-warning-subtle rounded-pill px-3">Pending</span>
                            </c:when>
                            <c:when test="${ach.status == 'rejected'}">
                              <span class="badge bg-danger-subtle text-danger border border-danger-subtle rounded-pill px-3">Rejected</span>
                            </c:when>
                            <c:otherwise>
                              <span class="badge bg-secondary-subtle text-secondary rounded-pill px-3">${ach.status}</span>
                            </c:otherwise>
                          </c:choose>
                        </td>
                        <td class="px-4 py-3 text-end fw-semibold">
                          <c:choose>
                            <c:when test="${ach.activityPoints > 0 and (ach.status == 'approved' or ach.status == 'verified')}">
                              <span style="color: #6366f1;">${ach.activityPoints}</span>
                            </c:when>
                            <c:otherwise>
                              <span class="text-muted">—</span>
                            </c:otherwise>
                          </c:choose>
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

    </div>
  </div>

</main>

<!-- Edit Student Modal -->
<div class="modal fade" id="editStudentModal" tabindex="-1" aria-labelledby="editStudentModalLabel" aria-hidden="true">
  <div class="modal-dialog">
    <div class="modal-content border-0 shadow" style="border-radius: var(--cb-radius);">
      <div class="modal-header border-bottom-0 pb-0">
        <h5 class="modal-title fw-bold" id="editStudentModalLabel">Edit Student Profile</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>
      <form action="${pageContext.request.contextPath}/admin/students" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
        <input type="hidden" name="action" value="update_profile">
        <input type="hidden" name="studentId" value="${student.id}">
        <div class="modal-body">
          <div class="mb-3">
            <label for="editStudentName" class="form-label fw-medium">Full Name</label>
            <input type="text" class="form-control" id="editStudentName" name="name" value="${fn:escapeXml(student.name)}" required>
          </div>
          <div class="mb-3">
            <label for="editStudentEmail" class="form-label fw-medium">Email Address</label>
            <input type="email" class="form-control" id="editStudentEmail" name="email" value="${fn:escapeXml(student.email)}" required>
          </div>
          <div class="mb-3">
            <label for="editStudentAdmission" class="form-label fw-medium">Admission Number</label>
            <input type="text" class="form-control" id="editStudentAdmission" name="admission_number" value="${fn:escapeXml(student.admissionNumber)}" required>
          </div>
          <div class="mb-3">
            <label for="editStudentRegister" class="form-label fw-medium">Register Number</label>
            <input type="text" class="form-control" id="editStudentRegister" name="register_number" value="${fn:escapeXml(student.registerNumber)}" required>
          </div>
          <div class="mb-3">
            <label for="editStudentDepartment" class="form-label fw-medium">Department</label>
            <select class="form-select" id="editStudentDepartment" name="department" required>
              <option value="" disabled>Select Department</option>
              <c:forEach var="dept" items="${departments}">
                  <c:set var="deptIdStr">${dept.id}</c:set>
                  <option value="${fn:escapeXml(dept.name)}" ${fn:escapeXml(student.department == deptIdStr || student.department == dept.name ? 'selected' : '')}>${fn:escapeXml(dept.name)}</option>
              </c:forEach>
            </select>
          </div>
          <!-- Institution is not editable by Academic Admin, so we don't include it in the form -->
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
