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
                    <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/teacher/students" class="text-decoration-none">My Students</a></li>
                    <li class="breadcrumb-item active" aria-current="page">${fn:escapeXml(student.name)}</li>
                </ol>
            </nav>
            <h1 class="h2 fw-bold" style="color: var(--cb-dark);">Student Profile</h1>
        </div>
        <a href="${pageContext.request.contextPath}/teacher/students" class="btn btn-light border d-flex align-items-center gap-2">
            <i class="bi bi-arrow-left"></i> Back to Students
        </a>
    </div>

    <div class="row g-4 mb-4">
        <!-- Student Info Card -->
        <div class="col-lg-4">
            <div class="card border-0 shadow-sm p-4 text-center">
                <div class="mx-auto mb-3" style="width: 100px; height: 100px;">
                    <c:choose>
                        <c:when test="${not empty student.avatar}">
                            <img src="${pageContext.request.contextPath}/avatar/${student.avatar}" alt="${fn:escapeXml(student.name)}"
                                 class="rounded-circle" style="width: 100%; height: 100%; object-fit: cover; border: 3px solid var(--cb-primary-soft);">
                        </c:when>
                        <c:otherwise>
                            <div class="bg-primary bg-opacity-10 rounded-circle d-flex align-items-center justify-content-center w-100 h-100"
                                 style="border: 3px solid var(--cb-primary-soft);">
                                <span class="fw-bold" style="font-size: 2.5rem; color: var(--cb-primary);">
                                    ${fn:escapeXml(not empty student.name ? student.name.substring(0,1).toUpperCase() : '?')}
                                </span>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
                <h5 class="fw-bold mb-1" style="color: var(--cb-dark);">${fn:escapeXml(student.name)}</h5>
                <p class="text-muted small mb-3">${fn:escapeXml(student.email)}</p>

                <c:if test="${not empty student.institution}">
                    <div class="d-flex align-items-center justify-content-center gap-2 mb-1">
                        <i class="bi bi-building text-muted small"></i>
                        <span class="small text-muted">${fn:escapeXml(student.institution)}</span>
                    </div>
                </c:if>
                <c:if test="${not empty student.departmentName}">
                    <div class="d-flex align-items-center justify-content-center gap-2 mb-3">
                        <i class="bi bi-mortarboard text-muted small"></i>
                        <span class="small text-muted">${fn:escapeXml(student.departmentName)}</span>
                    </div>
                </c:if>


            </div>
        </div>

        <!-- Stats Cards -->
        <div class="col-lg-8">
            <div class="row row-cols-2 row-cols-md-3 g-3 mb-3">
                <!-- Total -->
                <div class="col">
                    <div class="card h-100 p-3 border-0 shadow-sm">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="text-muted small fw-semibold">Total</span>
                            <i class="bi bi-trophy text-primary"></i>
                        </div>
                        <h3 class="fw-bold mb-0">${totalAchievements}</h3>
                    </div>
                </div>
                <!-- Academic -->
                <div class="col">
                    <div class="card h-100 p-3 border-0 shadow-sm">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="text-muted small fw-semibold">Academic</span>
                            <i class="bi bi-book text-info"></i>
                        </div>
                        <h3 class="fw-bold mb-0">${academicCount}</h3>
                    </div>
                </div>
                <!-- Extracurricular -->
                <div class="col">
                    <div class="card h-100 p-3 border-0 shadow-sm">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="text-muted small fw-semibold">Extracurricular</span>
                            <i class="bi bi-palette text-warning"></i>
                        </div>
                        <h3 class="fw-bold mb-0">${extracurricularCount}</h3>
                    </div>
                </div>
                <!-- Professional -->
                <div class="col">
                    <div class="card h-100 p-3 border-0 shadow-sm">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="text-muted small fw-semibold">Professional</span>
                            <i class="bi bi-briefcase text-success"></i>
                        </div>
                        <h3 class="fw-bold mb-0">${professionalCount}</h3>
                    </div>
                </div>
                <!-- Approved -->
                <div class="col">
                    <div class="card h-100 p-3 border-0 shadow-sm">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="text-muted small fw-semibold">Approved</span>
                            <i class="bi bi-check-circle text-success"></i>
                        </div>
                        <h3 class="fw-bold mb-0 text-success">${approvedCount}</h3>
                    </div>
                </div>
                <!-- Pending -->
                <div class="col">
                    <div class="card h-100 p-3 border-0 shadow-sm">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="text-muted small fw-semibold">Pending</span>
                            <i class="bi bi-clock text-warning"></i>
                        </div>
                        <h3 class="fw-bold mb-0 text-warning">${pendingCount}</h3>
                    </div>
                </div>
                <!-- Total Activity Points -->
                <div class="col">
                    <div class="card h-100 p-3 border-0 shadow-sm">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="text-muted small fw-semibold text-truncate">Activity Points</span>
                            <i class="bi bi-star-fill text-warning"></i>
                        </div>
                        <h3 class="fw-bold mb-0">${totalActivityPoints}</h3>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Achievements Table -->
    <div class="card p-0 border-0 shadow-sm">
        <div class="card-header bg-white border-bottom py-3 px-4 d-flex justify-content-between align-items-center">
            <h5 class="fw-bold mb-0"><i class="bi bi-trophy me-2" style="color: var(--cb-primary);"></i>Achievements</h5>
            <div>
                <select id="statusFilter" class="form-select form-select-sm" onchange="filterAchievements()">
                    <option value="all">All Statuses</option>
                    <option value="approved">Approved</option>
                    <option value="pending">Pending</option>
                    <option value="rejected">Rejected</option>
                </select>
            </div>
        </div>
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light text-muted small">
                    <tr>
                        <th class="ps-4">Title & Description</th>
                        <th>Type / Category</th>
                        <th>Certificate</th>
                        <th>Status</th>
                        <th>Points</th>
                        <th>Date</th>
                        <th class="text-end pe-4">Actions</th>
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
                        <c:when test="${not empty studentAchievements}">
                            <c:forEach var="a" items="${studentAchievements}">
                                <tr class="achievement-row" data-status="${a.status}">
                                    <td class="ps-4">
                                        <div class="d-flex align-items-center py-2">
                                            <div class="bg-primary bg-opacity-10 text-primary rounded-circle d-flex align-items-center justify-content-center me-3"
                                                 style="width: 40px; height: 40px;">
                                                <i class="bi bi-trophy"></i>
                                            </div>
                                            <div>
                                                <h6 class="mb-0 fw-bold d-flex align-items-center gap-2">
                                                    ${fn:escapeXml(a.title)}
                                                    <c:if test="${not empty a.prizeRank}">
                                                        <span class="badge bg-warning text-dark border border-warning" style="font-size: 0.7em;">
                                                            <i class="bi bi-award-fill me-1"></i>${fn:escapeXml(a.prizeRank)}
                                                        </span>
                                                    </c:if>
                                                </h6>
                                                <span class="text-muted small text-truncate d-inline-block" style="max-width:300px;">
                                                    ${fn:escapeXml(empty a.description ? 'No description provided.' : a.description)}
                                                </span>
                                            </div>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="d-flex flex-column">
                                            <span class="fw-semibold text-capitalize mb-1" style="font-size: 0.85rem;">${a.type}</span>
                                            <span class="badge bg-light text-dark border text-start w-auto align-self-start">
                                                ${fn:escapeXml(a.category != null ? a.category.name : 'Uncategorized')}
                                            </span>
                                        </div>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${not empty a.fileName}">
                                                <div class="d-flex gap-2 align-items-center">
                                                    <a href="${pageContext.request.contextPath}/files/certificate/${a.id}/${fn:escapeXml(a.fileName)}?mode=view" target="_blank" class="badge bg-success bg-opacity-10 text-success border border-success border-opacity-25 d-inline-flex align-items-center gap-1 text-decoration-none">
                                                        <i class="bi bi-file-earmark-check"></i> View
                                                    </a>
                                                    <a href="${pageContext.request.contextPath}/files/certificate/${a.id}/${fn:escapeXml(a.fileName)}?mode=download" class="badge bg-primary bg-opacity-10 text-primary border border-primary border-opacity-25 d-inline-flex align-items-center gap-1 text-decoration-none" title="Download">
                                                        <i class="bi bi-download"></i> DL
                                                    </a>
                                                </div>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="text-muted small">—</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${a.status == 'approved' || a.status == 'verified'}">
                                                <span class="badge bg-success bg-opacity-10 text-success rounded-pill px-3 py-2 border border-success border-opacity-25">Approved</span>
                                            </c:when>
                                            <c:when test="${a.status == 'forwarded'}">
                                                <span class="badge bg-info bg-opacity-10 text-info rounded-pill px-3 py-2 border border-info border-opacity-25">Forwarded</span>
                                            </c:when>
                                            <c:when test="${a.status == 'rejected'}">
                                                <span class="badge bg-danger bg-opacity-10 text-danger rounded-pill px-3 py-2 border border-danger border-opacity-25">Rejected</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-warning bg-opacity-10 text-warning rounded-pill px-3 py-2 border border-warning border-opacity-25">Pending</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${a.activityPoints > 0 and (a.status == 'approved' or a.status == 'verified')}">
                                                <span class="badge bg-warning bg-opacity-10 text-dark fw-bold border border-warning border-opacity-50"><i class="bi bi-star-fill text-warning me-1"></i>${a.activityPoints}</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="text-muted small">—</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="text-muted small">${a.formattedDate}</td>
                                    <td class="text-end pe-4">
                                        <c:if test="${a.status == 'pending'}">
                                            <form id="approve_form_${a.id}" action="${pageContext.request.contextPath}/admin/achievements" method="POST" class="d-flex justify-content-end gap-2 m-0">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                                <input type="hidden" name="id" value="${a.id}">
                                                <input type="hidden" name="action" id="action_${a.id}" value="forward">
                                                <button type="button" class="btn btn-sm btn-outline-danger" 
                                                        onclick="document.getElementById('action_${a.id}').value='reject'; this.form.submit();">
                                                    Reject
                                                </button>
                                                <button type="submit" class="btn btn-sm btn-primary">
                                                    Forward
                                                </button>
                                            </form>
                                        </c:if>
                                    </td>
                                </tr>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <tr>
                                <td colspan="6" class="text-center py-5 text-muted">
                                    <div class="mb-3"><i class="bi bi-inbox fs-1 text-light"></i></div>
                                    <h6 class="fw-semibold text-dark">No achievements found</h6>
                                    <p class="small mb-0">This student hasn't recorded any achievements yet.</p>
                                </td>
                            </tr>
                        </c:otherwise>
                    </c:choose>
                </tbody>
            </table>
        </div>

        <!-- Results Count -->
        <div class="card-footer bg-white border-top py-3 px-4 d-flex align-items-center justify-content-between">
            <span class="text-muted small">
                Showing ${fn:length(studentAchievements)} achievement${fn:length(studentAchievements) != 1 ? 's' : ''}
            </span>
        </div>
    </div>
</main>

<jsp:include page="includes/footer.jsp" />
