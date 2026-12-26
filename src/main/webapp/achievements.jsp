<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib uri="jakarta.tags.core" prefix="c" %>
    <%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
        <jsp:include page="includes/header.jsp" />
        <jsp:include page="includes/sidebar.jsp" />

        <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content pb-5">
            <div
                class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
                <h1 class="h2 fw-bold" style="color: var(--jm-dark-blue);">Achievements</h1>
                <c:if test="${sessionScope.user.role != 'teacher'}">
                <div class="btn-toolbar mb-2 mb-md-0">
                    <a href="achievements?action=add" class="btn btn-sm btn-primary d-flex align-items-center gap-2">
                        <i class="bi bi-plus-lg"></i> Add Achievement
                    </a>
                </div>
                </c:if>
            </div>

            <!-- Filters Area -->
            <div class="card mb-4 p-3 border-0 shadow-sm bg-white">
                <form class="row g-3 align-items-end" method="GET" action="achievements">
                    <div class="col-md-3">
                        <label class="form-label small fw-semibold text-muted mb-1">Search</label>
                        <div class="input-group input-group-sm">
                            <span class="input-group-text bg-white bg-opacity-10 border-end-0"><i
                                    class="bi bi-search text-muted"></i></span>
                            <input type="text" class="form-control border-start-0 ps-0" name="search"
                                placeholder="Search by name..." value="${filterSearch}">
                        </div>
                    </div>
                    <div class="col-md-2">
                        <label class="form-label small fw-semibold text-muted mb-1">Type</label>
                        <select class="form-select form-select-sm" name="type">
                            <option value="">All Types</option>
                            <option value="academic" ${filterType == 'academic' ? 'selected' : ''}>Academic</option>
                            <option value="extracurricular" ${filterType == 'extracurricular' ? 'selected' : ''}>Extracurricular</option>
                            <option value="professional" ${filterType == 'professional' ? 'selected' : ''}>Professional</option>
                        </select>
                    </div>
                    <div class="col-md-2">
                        <label class="form-label small fw-semibold text-muted mb-1">Status</label>
                        <select class="form-select form-select-sm" name="status">
                            <option value="">All Statuses</option>
                            <option value="approved" ${filterStatus == 'approved' ? 'selected' : ''}>Approved</option>
                            <option value="pending" ${filterStatus == 'pending' ? 'selected' : ''}>Pending</option>
                            <option value="rejected" ${filterStatus == 'rejected' ? 'selected' : ''}>Rejected</option>
                        </select>
                    </div>
                    <div class="col-md-2">
                        <label class="form-label small fw-semibold text-muted mb-1">Category</label>
                        <select class="form-select form-select-sm" name="categoryId">
                            <option value="">All Categories</option>
                            <c:forEach var="cat" items="${categories}">
                                <option value="${cat.id}" ${filterCategoryId == cat.id ? 'selected' : ''}>${fn:escapeXml(cat.name)}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-md-3 d-flex gap-2 mt-auto">
                        <button type="submit" class="btn btn-sm btn-primary flex-grow-1">
                            <i class="bi bi-funnel me-1"></i>Apply
                        </button>
                        <a href="achievements" class="btn btn-sm btn-outline-secondary">Clear</a>
                    </div>
                </form>
            </div>

            <!-- Achievements Data Table -->
            <div class="card p-0 border-0 shadow-sm">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light text-muted small">
                            <tr>
                                <th class="ps-4" style="width: 40%;">Title & Description</th>
                                <th>Type / Category</th>
                                <th>Certificate</th>
                                <th>Status</th>
                                <th>Date</th>
                                <th class="pe-4 text-end">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${not empty achievements}">
                                    <c:forEach var="a" items="${achievements}">
                                        <tr>
                                            <td class="ps-4">
                                                <div class="d-flex align-items-center py-2">
                                                    <div class="avatar bg-primary bg-opacity-10 text-primary rounded-circle d-flex align-items-center justify-content-center me-3 flex-shrink-0"
                                                        style="width: 40px; height: 40px;">
                                                        <i class="bi bi-trophy"></i>
                                                    </div>
                                                    <div>
                                                        <h6 class="mb-0 fw-bold d-flex align-items-center gap-2">
                                                            <c:out value="${a.title}" />
                                                            <c:if test="${not empty a.prizeRank}">
                                                                <span class="badge bg-warning text-dark border border-warning" style="font-size: 0.7em;">
                                                                    <i class="bi bi-award-fill me-1"></i>${fn:escapeXml(a.prizeRank)}
                                                                </span>
                                                            </c:if>
                                                        </h6>
                                                        <span class="text-muted small text-truncate d-inline-block"
                                                            style="max-width:300px;">
                                                            <c:out value="${empty a.description ? 'No description provided.' : a.description}" />
                                                        </span>
                                                    </div>
                                                </div>
                                            </td>
                                            <td>
                                                <div class="d-flex flex-column">
                                                    <span class="fw-semibold text-capitalize mb-1"
                                                        style="font-size: 0.85rem;">${a.type}</span>
                                                    <span
                                                        class="badge bg-light text-dark border text-start w-auto align-self-start"><c:out value="${a.category != null ? a.category.name : 'Uncategorized'}" /></span>
                                                </div>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${not empty a.fileName}">
                                                        <a href="files/certificate?id=${a.id}"
                                                           class="btn btn-sm btn-outline-primary d-inline-flex align-items-center gap-1"
                                                           title="Download ${fn:escapeXml(a.fileName)}">
                                                            <c:choose>
                                                                <c:when test="${a.fileType != null && a.fileType.startsWith('image/')}">
                                                                    <i class="bi bi-file-earmark-image"></i>
                                                                </c:when>
                                                                <c:when test="${a.fileType == 'application/pdf'}">
                                                                    <i class="bi bi-file-earmark-pdf"></i>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <i class="bi bi-file-earmark"></i>
                                                                </c:otherwise>
                                                            </c:choose>
                                                            <span class="small">${a.formattedFileSize}</span>
                                                        </a>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="text-muted small">—</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${a.status == 'approved' || a.status == 'verified'}">
                                                        <div class="d-flex flex-column align-items-start gap-1">
                                                            <span class="badge bg-success bg-opacity-10 text-success rounded-pill px-3 py-2 border border-success border-opacity-25">Approved</span>
                                                            <c:if test="${a.activityPoints > 0 and (a.status == 'approved' or a.status == 'verified')}">
                                                                <span class="small fw-bold text-success"><i class="bi bi-star-fill text-warning me-1"></i>+${a.activityPoints} pts</span>
                                                            </c:if>
                                                        </div>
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
                                            <td class="text-muted small">${a.formattedDate}</td>
                                            <td class="pe-4 text-end">
                                                <c:if test="${sessionScope.user.role != 'teacher'}">
                                                <a href="achievements?action=edit&id=${a.id}"
                                                    class="btn btn-sm btn-light border text-primary me-1" title="Edit">
                                                    <i class="bi bi-pencil"></i>
                                                </a>
                                                </c:if>
                                                <c:if test="${not empty a.fileName}">
                                                    <a href="files/certificate?id=${a.id}"
                                                        class="btn btn-sm btn-light border text-success me-1" title="Download Certificate">
                                                        <i class="bi bi-download"></i>
                                                    </a>
                                                </c:if>
                                                <c:if test="${sessionScope.user.role != 'teacher'}">
                                                <button type="button" class="btn btn-sm btn-light border text-danger"
                                                    title="Delete" data-bs-toggle="modal"
                                                    data-bs-target="#deleteModal${a.id}">
                                                    <i class="bi bi-trash"></i>
                                                </button>
                                                </c:if>

                                                <!-- Delete Confirmation Modal -->
                                                <div class="modal fade text-start" id="deleteModal${a.id}" tabindex="-1"
                                                    aria-labelledby="deleteModalLabel${a.id}" aria-hidden="true">
                                                    <div class="modal-dialog modal-dialog-centered">
                                                        <div class="modal-content border-0 shadow">
                                                            <div class="modal-header border-bottom-0 pb-0">
                                                                <h5 class="modal-title fw-bold text-danger"
                                                                    id="deleteModalLabel${a.id}"><i
                                                                        class="bi bi-exclamation-triangle-fill me-2"></i>
                                                                    Delete Achievement</h5>
                                                                <button type="button" class="btn-close"
                                                                    data-bs-dismiss="modal" aria-label="Close"></button>
                                                            </div>
                                                            <div class="modal-body">
                                                                Are you sure you want to delete the achievement
                                                                <strong>"<c:out value="${a.title}" />"</strong>?
                                                                <c:if test="${not empty a.fileName}">
                                                                    <br><span class="text-muted small">The uploaded certificate file will also be permanently deleted.</span>
                                                                </c:if>
                                                                <br>
                                                                <span class="text-muted small">This action cannot be undone.</span>
                                                            </div>
                                                            <div class="modal-footer border-top-0 pt-0">
                                                                <button type="button" class="btn btn-light border"
                                                                    data-bs-dismiss="modal">Cancel</button>
                                                                <form action="achievements" method="POST" class="d-inline">
                                                                    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                                                    <input type="hidden" name="action" value="delete">
                                                                    <input type="hidden" name="id" value="${a.id}">
                                                                    <button type="submit" class="btn btn-danger">Yes, Delete It</button>
                                                                </form>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <tr>
                                        <td colspan="6" class="text-center py-5 text-muted">
                                            <div class="mb-3"><i class="bi bi-inbox fs-1 text-light"></i></div>
                                            <h6 class="fw-semibold text-dark">No achievements found</h6>
                                            <p class="small mb-3">You haven't recorded any achievements yet.</p>
                                            <a href="achievements?action=add" class="btn btn-sm btn-primary">Add Your
                                                First Achievement</a>
                                        </td>
                                    </tr>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>

                <!-- Results Count -->
                <div class="card-footer bg-white border-top py-3 d-flex align-items-center justify-content-between">
                    <span class="text-muted small">
                        Showing ${fn:length(achievements)} achievement${fn:length(achievements) != 1 ? 's' : ''}
                    </span>
                </div>
            </div>
        </main>

        <jsp:include page="includes/footer.jsp" />