<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<jsp:include page="includes/header.jsp" />
<jsp:include page="includes/sidebar.jsp" />

<main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content pb-5">

  <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
    <div>
      <nav aria-label="breadcrumb">
        <ol class="breadcrumb mb-1 small text-muted">
          <li class="breadcrumb-item active" aria-current="page">Super Admin</li>
        </ol>
      </nav>
      <h1 class="h2 fw-bold" style="color: var(--cb-dark);">
        <i class="bi bi-speedometer2 me-2" style="color: #7c3aed;"></i>Super Admin Dashboard
      </h1>
      <p class="text-muted mb-0">Platform overview — all institutions at a glance.</p>
    </div>
  </div>

  <!-- Platform-Wide Totals -->
  <div class="row g-3 mb-4">
    <div class="col-md-6 col-xl-3">
      <div class="card border-0 shadow-sm h-100" style="border-radius: var(--cb-radius);">
        <div class="card-body d-flex align-items-center gap-3">
          <div class="rounded-3 d-flex align-items-center justify-content-center" style="width: 52px; height: 52px; background: rgba(124, 58, 237, 0.1);">
            <i class="bi bi-building fs-4" style="color: #7c3aed;"></i>
          </div>
          <div>
            <div class="text-muted small fw-medium">Institutions</div>
            <div class="fs-4 fw-bold text-dark">${institutionCount}</div>
          </div>
        </div>
      </div>
    </div>
    <div class="col-md-6 col-xl-3">
      <div class="card border-0 shadow-sm h-100" style="border-radius: var(--cb-radius);">
        <div class="card-body d-flex align-items-center gap-3">
          <div class="rounded-3 d-flex align-items-center justify-content-center" style="width: 52px; height: 52px; background: rgba(59, 130, 246, 0.1);">
            <i class="bi bi-mortarboard fs-4" style="color: #3b82f6;"></i>
          </div>
          <div>
            <div class="text-muted small fw-medium">Total Students</div>
            <div class="fs-4 fw-bold text-dark">${totalStudents}</div>
          </div>
        </div>
      </div>
    </div>
    <div class="col-md-6 col-xl-3">
      <div class="card border-0 shadow-sm h-100" style="border-radius: var(--cb-radius);">
        <div class="card-body d-flex align-items-center gap-3">
          <div class="rounded-3 d-flex align-items-center justify-content-center" style="width: 52px; height: 52px; background: rgba(16, 185, 129, 0.1);">
            <i class="bi bi-person-workspace fs-4" style="color: #10b981;"></i>
          </div>
          <div>
            <div class="text-muted small fw-medium">Total Teachers</div>
            <div class="fs-4 fw-bold text-dark">${totalTeachers}</div>
          </div>
        </div>
      </div>
    </div>
    <div class="col-md-6 col-xl-3">
      <div class="card border-0 shadow-sm h-100" style="border-radius: var(--cb-radius);">
        <div class="card-body d-flex align-items-center gap-3">
          <div class="rounded-3 d-flex align-items-center justify-content-center" style="width: 52px; height: 52px; background: rgba(245, 158, 11, 0.1);">
            <i class="bi bi-collection fs-4" style="color: #f59e0b;"></i>
          </div>
          <div>
            <div class="text-muted small fw-medium">Total Groups</div>
            <div class="fs-4 fw-bold text-dark">${totalGroups}</div>
          </div>
        </div>
      </div>
    </div>
  </div>

  <!-- Quick Actions -->
  <div class="card border-0 shadow-sm mb-4" style="border-radius: var(--cb-radius);">
    <div class="card-body">
      <h5 class="fw-bold mb-3" style="color: var(--cb-dark);"><i class="bi bi-lightning-charge me-2" style="color: #7c3aed;"></i>Quick Actions</h5>
      <div class="d-flex flex-wrap gap-2">
        <a href="${pageContext.request.contextPath}/superadmin/users?action=create&role=academic_admin" class="btn btn-outline-success btn-sm px-3">
          <i class="bi bi-person-plus me-1"></i> Create Academic Admin
        </a>
      </div>
    </div>
  </div>

  <!-- Per-Institution Breakdown -->
  <h5 class="fw-bold mb-3" style="color: var(--cb-dark);">
    <i class="bi bi-building me-2" style="color: #7c3aed;"></i>Institution Breakdown
  </h5>

  <c:choose>
    <c:when test="${empty institutionMetrics}">
      <div class="alert alert-info border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
        <i class="bi bi-info-circle-fill me-2"></i>No institutions found. Create users to populate this view.
      </div>
    </c:when>
    <c:otherwise>
      <div class="row g-3 mb-4">
        <c:forEach var="m" items="${institutionMetrics}">
          <div class="col-lg-6 col-xl-4">
            <div class="card border-0 shadow-sm h-100" style="border-radius: var(--cb-radius); border-left: 4px solid #7c3aed;">
              <div class="card-body">
                <!-- Institution Header -->
                <div class="d-flex align-items-center gap-2 mb-3">
                  <div class="rounded-circle d-flex align-items-center justify-content-center"
                       style="width: 36px; height: 36px; background: rgba(124, 58, 237, 0.1); flex-shrink: 0;">
                    <i class="bi bi-building" style="color: #7c3aed; font-size: 1rem;"></i>
                  </div>
                  <div class="flex-grow-1 min-width-0">
                    <h6 class="fw-bold mb-0 text-dark text-truncate" title="${m.institutionName}">${m.institutionName}</h6>
                    <span class="small text-muted">${m.totalUsers} total users</span>
                  </div>
                </div>

                <!-- User Counts -->
                <div class="row g-2 mb-3">
                  <div class="col-4 text-center">
                    <div class="rounded-2 py-2" style="background: rgba(59, 130, 246, 0.06);">
                      <div class="fs-5 fw-bold" style="color: #3b82f6;">${m.studentCount}</div>
                      <div class="small text-muted" style="font-size: 0.7rem;">Students</div>
                    </div>
                  </div>
                  <div class="col-4 text-center">
                    <div class="rounded-2 py-2" style="background: rgba(16, 185, 129, 0.06);">
                      <div class="fs-5 fw-bold" style="color: #10b981;">${m.teacherCount}</div>
                      <div class="small text-muted" style="font-size: 0.7rem;">Teachers</div>
                    </div>
                  </div>
                  <div class="col-4 text-center">
                    <div class="rounded-2 py-2" style="background: rgba(124, 58, 237, 0.06);">
                      <div class="fs-5 fw-bold" style="color: #7c3aed;">${m.adminCount}</div>
                      <div class="small text-muted" style="font-size: 0.7rem;">Admins</div>
                    </div>
                  </div>
                </div>

                <!-- Groups & Achievements -->
                <div class="d-flex justify-content-between align-items-center border-top pt-2">
                  <div class="d-flex gap-2">
                    <span class="badge bg-warning bg-opacity-10 text-dark fw-normal" title="Student Groups">
                      <i class="bi bi-collection me-1"></i>${m.groupCount} groups
                    </span>
                    <c:if test="${m.pendingAchievements > 0}">
                      <span class="badge bg-danger bg-opacity-10 text-danger fw-normal" title="Pending Achievements">
                        <i class="bi bi-clock me-1"></i>${m.pendingAchievements} pending
                      </span>
                    </c:if>
                    <c:if test="${m.forwardedAchievements > 0}">
                      <span class="badge bg-info bg-opacity-10 text-info fw-normal" title="Forwarded Achievements">
                        <i class="bi bi-send me-1"></i>${m.forwardedAchievements} forwarded
                      </span>
                    </c:if>
                  </div>
                  <c:if test="${m.approvedAchievements > 0}">
                    <span class="badge bg-success bg-opacity-10 text-success fw-normal" title="Approved Achievements">
                      <i class="bi bi-check-circle me-1"></i>${m.approvedAchievements}
                    </span>
                  </c:if>
                </div>
              </div>
            </div>
          </div>
        </c:forEach>
      </div>
    </c:otherwise>
  </c:choose>

</main>
<jsp:include page="includes/footer.jsp" />
