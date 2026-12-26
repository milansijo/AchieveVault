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
          <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/admin/achievements" class="text-decoration-none text-warning">Administration</a></li>
          <li class="breadcrumb-item active" aria-current="page">Audit Log</li>
        </ol>
      </nav>
      <h1 class="h2 fw-bold" style="color: var(--cb-dark);">
        <i class="bi bi-journal-check me-2 text-warning"></i>Point Assignment Audit Log
      </h1>
      <p class="text-muted mb-0">Trace point assignments for your institution. Total entries: <strong>${totalLogs}</strong>.</p>
    </div>
  </div>

  <!-- Filters Area -->
  <div class="card mb-4 p-3 border-0 shadow-sm bg-white" style="border-radius: var(--cb-radius);">
      <form class="row g-3 align-items-end" method="GET" action="${pageContext.request.contextPath}/admin/audit-log">
          <div class="col-md-2">
              <label class="form-label small fw-semibold text-muted mb-1">Department</label>
              <select class="form-select form-select-sm" name="department">
                  <option value="">All Departments</option>
                  <c:forEach var="dept" items="${departments}">
                      <c:set var="deptIdStr">${dept.id}</c:set>
                      <option value="${dept.id}" ${fn:escapeXml(filterDepartment == deptIdStr || filterDepartment == dept.name ? 'selected' : '')}>${fn:escapeXml(dept.name)}</option>
                  </c:forEach>
              </select>
          </div>
          <div class="col-md-2">
              <label class="form-label small fw-semibold text-muted mb-1">Student Group</label>
              <select class="form-select form-select-sm" name="groupId">
                  <option value="">All Groups</option>
                  <c:forEach var="grp" items="${groups}">
                      <option value="${grp.id}" ${filterGroupId == grp.id ? 'selected' : ''}>${fn:escapeXml(grp.groupName)}</option>
                  </c:forEach>
              </select>
          </div>
          <div class="col-md-2">
              <label class="form-label small fw-semibold text-muted mb-1">Approved By</label>
              <select class="form-select form-select-sm" name="adminId">
                  <option value="">All Admins</option>
                  <c:forEach var="admin" items="${admins}">
                      <option value="${admin.id}" ${filterAdminId == admin.id ? 'selected' : ''}>${fn:escapeXml(admin.name)}</option>
                  </c:forEach>
              </select>
          </div>
          <div class="col-md-2">
              <label class="form-label small fw-semibold text-muted mb-1">From Date</label>
              <input type="date" class="form-control form-control-sm" name="dateFrom" value="${filterDateFrom}">
          </div>
          <div class="col-md-2">
              <label class="form-label small fw-semibold text-muted mb-1">To Date</label>
              <input type="date" class="form-control form-control-sm" name="dateTo" value="${filterDateTo}">
          </div>
          <div class="col-md-2 d-flex flex-column gap-2 mt-auto">
              <div class="form-check form-switch mb-1">
                  <input class="form-check-input" type="checkbox" id="overridesOnly" name="overridesOnly" value="true" ${filterOverrides == 'true' ? 'checked' : ''}>
                  <label class="form-check-label small fw-semibold text-muted" for="overridesOnly">Overrides Only</label>
              </div>
              <div class="d-flex gap-2">
                  <button type="submit" class="btn btn-sm btn-warning flex-grow-1 text-dark fw-semibold">
                      <i class="bi bi-funnel me-1"></i>Apply
                  </button>
                  <a href="${pageContext.request.contextPath}/admin/audit-log" class="btn btn-sm btn-outline-secondary">Clear</a>
              </div>
          </div>
      </form>
  </div>

  <div class="card border-0 shadow-sm" style="border-radius: var(--cb-radius);">
    <div class="card-body p-0">
      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0" style="font-size: 0.85rem;">
          <thead class="table-light">
            <tr>
              <th class="py-3 px-3 fw-semibold text-muted">Achievement</th>
              <th class="py-3 px-3 fw-semibold text-muted">Student</th>
              <th class="py-3 px-3 fw-semibold text-muted">Department</th>
              <th class="py-3 px-3 fw-semibold text-muted">Group</th>
              <th class="py-3 px-3 fw-semibold text-muted">Category</th>
              <th class="py-3 px-2 fw-semibold text-muted text-center">Suggested</th>
              <th class="py-3 px-2 fw-semibold text-muted text-center">Assigned</th>
              <th class="py-3 px-2 fw-semibold text-muted text-center">Override?</th>
              <th class="py-3 px-3 fw-semibold text-muted">Approved By</th>
              <th class="py-3 px-3 fw-semibold text-muted">Date</th>
            </tr>
          </thead>
          <tbody>
            <c:choose>
              <c:when test="${empty logs}">
                <tr>
                  <td colspan="10" class="text-center py-5">
                    <div class="text-muted">
                      <i class="bi bi-journal-x fs-1 d-block mb-3"></i>
                      <h5 class="fw-semibold text-dark">No audit logs found</h5>
                      <p class="mb-0">Try adjusting your filters or check back later.</p>
                    </div>
                  </td>
                </tr>
              </c:when>
              <c:otherwise>
                <c:forEach var="log" items="${logs}">
                  <tr>
                    <td class="px-3 py-3 fw-semibold text-dark">${fn:escapeXml(log.achievementTitle)}</td>
                    <td class="px-3 py-3 text-muted">${fn:escapeXml(log.studentName)}</td>
                    <td class="px-3 py-3 text-muted">${fn:escapeXml(not empty log.departmentName ? log.departmentName : '-')}</td>
                    <td class="px-3 py-3 text-muted">${fn:escapeXml(not empty log.groupName ? log.groupName : '-')}</td>
                    <td class="px-3 py-3 text-muted">${fn:escapeXml(not empty log.categoryName ? log.categoryName : '-')}</td>
                    <td class="px-2 py-3 text-center">
                      <span class="badge bg-info bg-opacity-10 text-info fw-semibold">${log.suggestedPoints}</span>
                    </td>
                    <td class="px-2 py-3 text-center">
                      <span class="badge bg-primary bg-opacity-10 text-primary fw-bold">${log.assignedPoints}</span>
                    </td>
                    <td class="px-2 py-3 text-center">
                      <c:choose>
                        <c:when test="${log.overridden}">
                          <span class="badge bg-warning bg-opacity-10 text-warning"><i class="bi bi-pencil-fill me-1"></i>Yes</span>
                        </c:when>
                        <c:otherwise>
                          <span class="badge bg-success bg-opacity-10 text-success">Auto</span>
                        </c:otherwise>
                      </c:choose>
                    </td>
                    <td class="px-3 py-3 text-muted">${fn:escapeXml(log.adminName)}</td>
                    <td class="px-3 py-3 text-muted small">${log.loggedAt}</td>
                  </tr>
                </c:forEach>
              </c:otherwise>
            </c:choose>
          </tbody>
        </table>
      </div>
    </div>

    <!-- Pagination -->
    <c:if test="${totalPages > 1}">
      <div class="card-footer bg-white border-0 d-flex justify-content-center py-3">
        <nav>
          <ul class="pagination pagination-sm mb-0">
            <c:if test="${currentPage > 1}">
              <li class="page-item">
                <a class="page-link" href="${pageContext.request.contextPath}/admin/audit-log?page=${currentPage - 1}&department=${filterDepartment}&groupId=${filterGroupId}&adminId=${filterAdminId}&overridesOnly=${filterOverrides}&dateFrom=${filterDateFrom}&dateTo=${filterDateTo}">&laquo;</a>
              </li>
            </c:if>
            <c:forEach begin="1" end="${totalPages}" var="i">
              <li class="page-item ${i == currentPage ? 'active' : ''}">
                <a class="page-link" href="${pageContext.request.contextPath}/admin/audit-log?page=${i}&department=${filterDepartment}&groupId=${filterGroupId}&adminId=${filterAdminId}&overridesOnly=${filterOverrides}&dateFrom=${filterDateFrom}&dateTo=${filterDateTo}">${i}</a>
              </li>
            </c:forEach>
            <c:if test="${currentPage < totalPages}">
              <li class="page-item">
                <a class="page-link" href="${pageContext.request.contextPath}/admin/audit-log?page=${currentPage + 1}&department=${filterDepartment}&groupId=${filterGroupId}&adminId=${filterAdminId}&overridesOnly=${filterOverrides}&dateFrom=${filterDateFrom}&dateTo=${filterDateTo}">&raquo;</a>
              </li>
            </c:if>
          </ul>
        </nav>
      </div>
    </c:if>
  </div>

</main>
<jsp:include page="includes/footer.jsp" />
