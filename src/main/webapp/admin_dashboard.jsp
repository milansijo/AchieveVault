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
                    <li class="breadcrumb-item active" aria-current="page">Admin Panel</li>
                </ol>
            </nav>
            <h1 class="h2 fw-bold" style="color: var(--cb-dark);">
                <c:choose>
                    <c:when test="${adminRole == 'teacher'}">Pending Submissions (Teacher View)</c:when>
                    <c:when test="${adminRole == 'academic_admin'}">Final Approvals (Academic Admin View)</c:when>
                    <c:otherwise>Admin Dashboard</c:otherwise>
                </c:choose>
            </h1>
        </div>
    </div>

    <c:if test="${param.success == '1'}">
        <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
            <i class="bi bi-check-circle-fill fs-5"></i>
            <div><strong>Success!</strong> The achievement status was updated.</div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>
    <c:if test="${param.error == '1'}">
        <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
            <i class="bi bi-exclamation-triangle-fill fs-5"></i>
            <div><strong>Error!</strong> There was an issue processing the request.</div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>
    <c:if test="${param.error == 'invalid_status' || param.error == 'access'}">
        <div class="alert alert-warning alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
            <i class="bi bi-exclamation-circle-fill fs-5"></i>
            <div><strong>Not updated.</strong>
                <c:choose>
                    <c:when test="${param.error == 'invalid_status'}">This achievement is no longer awaiting your review. It may already have been forwarded, approved, or rejected.</c:when>
                    <c:otherwise>You can only review achievements from students in your assigned groups.</c:otherwise>
                </c:choose>
            </div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>

    <c:if test="${adminRole == 'academic_admin'}">
        <div class="card border-0 shadow-sm mb-4" style="border-radius: var(--cb-radius);">
            <div class="card-header bg-white border-bottom-0 pt-3 pb-0 px-4 d-flex justify-content-between align-items-center">
                <h5 class="fw-bold mb-0 text-dark"><i class="bi bi-diagram-3 me-2 text-primary"></i>Departments Overview</h5>
                <a href="${pageContext.request.contextPath}/admin/departments" class="btn btn-sm btn-outline-secondary">Manage</a>
            </div>
            <div class="card-body px-4 pt-3 pb-4">
                <c:choose>
                    <c:when test="${empty dashboardDepartments}">
                        <div class="text-muted small">
                            <i class="bi bi-info-circle me-1"></i> No departments configured yet. 
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="d-flex flex-wrap gap-2">
                            <c:forEach var="dept" items="${dashboardDepartments}">
                                <span class="badge bg-light text-dark border px-3 py-2 fw-medium shadow-sm d-flex align-items-center gap-2" style="font-size: 0.9rem;">
                                    <i class="bi bi-building text-muted"></i> ${fn:escapeXml(dept.name)}
                                </span>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </c:if>

    <div class="card border-0 shadow-sm mb-4">
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0" style="font-size: 0.95rem;">
                    <thead class="table-light">
                        <tr>
                            <th scope="col" class="py-3 px-4 fw-semibold text-muted">Student</th>
                            <th scope="col" class="py-3 px-4 fw-semibold text-muted">Achievement</th>
                            <th scope="col" class="py-3 px-4 fw-semibold text-muted">Type / Category</th>
                            <th scope="col" class="py-3 px-4 fw-semibold text-muted">Date</th>
                            <th scope="col" class="py-3 px-4 fw-semibold text-muted">Document</th>
                            <c:if test="${adminRole == 'academic_admin'}">
                                <th scope="col" class="py-3 px-4 fw-semibold text-muted text-center" style="width: 120px;">Points</th>
                            </c:if>
                            <th scope="col" class="py-3 px-4 fw-semibold text-muted text-end">Actions</th>
                        </tr>
                    </thead>
                    <tbody class="border-top-0">
                        <c:choose>
                            <c:when test="${empty adminAchievements}">
                                <tr>
                                <c:choose>
                                    <c:when test="${adminRole == 'academic_admin'}">
                                        <td colspan="7" class="text-center py-5">
                                    </c:when>
                                    <c:otherwise>
                                        <td colspan="6" class="text-center py-5">
                                    </c:otherwise>
                                </c:choose>
                                        <div class="text-muted">
                                            <i class="bi bi-inbox fs-1 d-block mb-3"></i>
                                            <h5 class="fw-semibold text-dark">No achievements to review!</h5>
                                            <p class="mb-0">All clear. Great job!</p>
                                        </div>
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="a" items="${adminAchievements}">
                                    <tr>
                                        <!-- Student Info -->
                                        <td class="px-4 py-3">
                                            <a href="${pageContext.request.contextPath}/admin/students?action=view&id=${a.userId}" class="fw-bold text-primary text-decoration-none d-block">${fn:escapeXml(not empty a.userName ? a.userName : 'Unknown User')}</a>
                                            <div class="small text-muted">${fn:escapeXml(not empty a.userEmail ? a.userEmail : 'No email')}</div>
                                            <c:if test="${not empty a.userDepartment}">
                                                <div class="mt-1">
                                                    <span class="badge bg-light text-secondary border" style="font-weight: normal;"><i class="bi bi-building me-1"></i>${fn:escapeXml(a.userDepartment)}</span>
                                                </div>
                                            </c:if>
                                        </td>
                                        
                                        <!-- Achievement Title & Desc -->
                                        <td class="px-4 py-3">
                                            <div class="fw-semibold text-dark d-flex align-items-center gap-2">
                                                ${fn:escapeXml(a.title)}
                                                <c:if test="${not empty a.prizeRank}">
                                                    <span class="badge bg-warning text-dark border border-warning" style="font-size: 0.7em;">
                                                        <i class="bi bi-award-fill me-1"></i>${fn:escapeXml(a.prizeRank)}
                                                    </span>
                                                </c:if>
                                            </div>
                                            <div class="small text-muted text-truncate" style="max-width: 250px;" title="${fn:escapeXml(a.description)}">
                                                ${fn:escapeXml(not empty a.description ? a.description : 'No description provided.')}
                                            </div>
                                        </td>
                                        
                                        <!-- Type / Category -->
                                        <td class="px-4 py-3">
                                            <span class="badge 
                                                <c:choose>
                                                    <c:when test="${a.type.toLowerCase() == 'academic'}">bg-primary</c:when>
                                                    <c:when test="${a.type.toLowerCase() == 'professional'}">bg-success</c:when>
                                                    <c:otherwise>bg-warning text-dark</c:otherwise>
                                                </c:choose> bg-opacity-10 
                                                <c:choose>
                                                    <c:when test="${a.type.toLowerCase() == 'academic'}">text-primary</c:when>
                                                    <c:when test="${a.type.toLowerCase() == 'professional'}">text-success</c:when>
                                                    <c:otherwise>text-warning text-dark</c:otherwise>
                                                </c:choose> fw-semibold me-1">
                                                ${a.type}
                                            </span>
                                            <div class="small text-muted mt-1">
                                                <c:if test="${not empty a.category}">
                                                    <i class="bi ${fn:escapeXml(a.category.icon)} me-1"></i>${fn:escapeXml(a.category.name)}
                                                </c:if>
                                            </div>
                                        </td>
                                        
                                        <!-- Date -->
                                        <td class="px-4 py-3 text-muted">
                                            ${a.formattedDate}
                                        </td>
                                        
                                        <!-- Document -->
                                        <td class="px-4 py-3">
                                            <c:if test="${not empty a.documentUrl}">
                                                <div class="d-flex gap-2">
                                                    <a href="${pageContext.request.contextPath}/files/certificate/${a.id}/${fn:escapeXml(a.fileName)}?mode=view" target="_blank" class="btn btn-sm btn-light border d-flex align-items-center gap-2 flex-grow-1 justify-content-center">
                                                        <i class="bi bi-file-earmark-pdf text-danger"></i> View
                                                    </a>
                                                    <a href="${pageContext.request.contextPath}/files/certificate/${a.id}/${fn:escapeXml(a.fileName)}?mode=download" class="btn btn-sm btn-light border d-flex align-items-center justify-content-center px-2" title="Download">
                                                        <i class="bi bi-download text-success"></i>
                                                    </a>
                                                </div>
                                            </c:if>
                                            <c:if test="${empty a.documentUrl}">
                                                <span class="text-muted small">No file</span>
                                            </c:if>
                                        </td>
                                        
                                        <!-- Points (Academic Admin only) -->
                                        <c:if test="${adminRole == 'academic_admin'}">
                                            <td class="px-4 py-3 text-center align-middle">
                                                <c:choose>
                                                    <c:when test="${a.hasPointRule}">
                                                        <div class="fw-bold text-primary fs-5" title="Auto-assigned based on rules">${a.suggestedPoints}</div>
                                                        <div class="small text-muted" style="font-size: 0.7em;">Auto</div>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <div class="fw-bold text-muted fs-5" title="No point rule defined">0</div>
                                                        <div class="small text-danger mt-1" style="font-size: 0.7em;">No Rule</div>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                        </c:if>
                                        
                                        <!-- Actions (Based on Role) -->
                                        <td class="px-4 py-3 text-end">
                                                <c:choose>
                                                    <c:when test="${adminRole == 'teacher'}">
                                                        <form action="${pageContext.request.contextPath}/admin/achievements" method="POST" class="d-inline">
                                                            <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                                            <input type="hidden" name="id" value="${a.id}">
                                                            <input type="hidden" name="action" value="reject">
                                                            <button type="submit" class="btn btn-sm btn-outline-danger me-1">Reject</button>
                                                        </form>
                                                        <form action="${pageContext.request.contextPath}/admin/achievements" method="POST" class="d-inline">
                                                            <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                                            <input type="hidden" name="id" value="${a.id}">
                                                            <input type="hidden" name="action" value="forward">
                                                            <button type="submit" class="btn btn-sm btn-primary">
                                                                <i class="bi bi-arrow-right-circle me-1"></i> Forward to Academics
                                                            </button>
                                                        </form>
                                                    </c:when>
                                                    <c:when test="${adminRole == 'academic_admin'}">
                                                        <form action="${pageContext.request.contextPath}/admin/achievements" method="POST" class="d-inline">
                                                            <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                                            <input type="hidden" name="id" value="${a.id}">
                                                            <input type="hidden" name="action" value="reject">
                                                            <button type="submit" class="btn btn-sm btn-outline-danger me-1">Reject</button>
                                                        </form>
                                                        
                                                        <button type="button" class="btn btn-sm btn-success" data-bs-toggle="modal" data-bs-target="#approveModal${a.id}">
                                                            <i class="bi bi-check-circle me-1"></i> Approve
                                                        </button>
                                                        
                                                        <!-- Approve Modal with its own form -->
                                                        <div class="modal fade text-start" id="approveModal${a.id}" tabindex="-1">
                                                          <div class="modal-dialog">
                                                            <div class="modal-content border-0 shadow">
                                                              <div class="modal-header border-0">
                                                                <h5 class="modal-title fw-bold"><i class="bi bi-check-circle text-success me-2"></i>Approve Achievement</h5>
                                                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                                              </div>
                                                              <form action="${pageContext.request.contextPath}/admin/achievements" method="POST">
                                                                <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                                                <input type="hidden" name="id" value="${a.id}">
                                                                <input type="hidden" name="action" value="approve">
                                                                <div class="modal-body">
                                                                  <p>You are about to approve <strong>${fn:escapeXml(a.title)}</strong> for ${fn:escapeXml(a.userName)}.</p>
                                                                  <div class="mb-3">
                                                                    <label class="form-label fw-semibold">Activity Points</label>
                                                                    <c:choose>
                                                                      <c:when test="${a.hasPointRule}">
                                                                        <div class="input-group">
                                                                          <input type="number" class="form-control" name="assignedPoints" value="${a.suggestedPoints}" required min="0">
                                                                          <span class="input-group-text bg-light text-muted">Auto-suggested</span>
                                                                        </div>
                                                                        <small class="text-muted d-block mt-1">You can override the suggested points if needed.</small>
                                                                      </c:when>
                                                                      <c:otherwise>
                                                                        <input type="number" class="form-control" name="assignedPoints" required min="0">
                                                                        <small class="text-warning d-block mt-1"><i class="bi bi-exclamation-triangle-fill"></i> No point rule set for this group and category. Enter manually.</small>
                                                                      </c:otherwise>
                                                                    </c:choose>
                                                                  </div>
                                                                </div>
                                                                <div class="modal-footer border-0">
                                                                  <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
                                                                  <button type="submit" class="btn btn-success">Confirm Approval</button>
                                                                </div>
                                                              </form>
                                                            </div>
                                                          </div>
                                                        </div>
                                                    </c:when>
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
</main>
<jsp:include page="includes/footer.jsp" />
