<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
        <jsp:include page="includes/header.jsp" />
        <jsp:include page="includes/sidebar.jsp" />

        <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content pb-5">

            <!-- Breadcrumb + Header -->
            <div class="pt-3 pb-2 mb-4 border-bottom">
                <nav aria-label="breadcrumb" class="mb-2">
                    <ol class="breadcrumb small mb-0">
                        <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/categories" class="text-decoration-none">Categories</a></li>
                        <li class="breadcrumb-item active" aria-current="page">${fn:escapeXml(category.name)}</li>
                    </ol>
                </nav>
                <div class="d-flex align-items-center gap-3">
                    <div class="bg-primary bg-opacity-10 text-primary rounded d-flex align-items-center justify-content-center"
                         style="width: 48px; height: 48px;">
                        <i class="bi ${fn:escapeXml(category.icon)} fs-4"></i>
                    </div>
                    <div>
                        <h1 class="h2 fw-bold mb-0" style="color: var(--jm-dark-blue);">${fn:escapeXml(category.name)}</h1>
                        <span class="badge bg-light text-dark border text-capitalize">${category.type}</span>
                        <span class="text-muted small ms-2">${achievements.size()} certificate(s)</span>
                    </div>
                </div>
            </div>

            <!-- Achievements Table -->
            <div class="card p-0 border-0 shadow-sm">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light text-muted small">
                            <tr>
                                <th class="ps-4" style="width: 40%;">Title</th>
                                <th>Type</th>
                                <th>Date</th>
                                <th>Status</th>
                                <th class="text-center">Certificate</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${not empty achievements}">
                                    <c:forEach var="a" items="${achievements}">
                                        <tr>
                                            <td class="ps-4">
                                                <div class="d-flex align-items-center py-2">
                                                    <div class="bg-primary bg-opacity-10 text-primary rounded-circle d-flex align-items-center justify-content-center me-3 flex-shrink-0"
                                                         style="width: 40px; height: 40px;">
                                                        <i class="bi bi-file-earmark-text"></i>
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
                                                        <c:if test="${not empty a.description}">
                                                            <span class="text-muted small text-truncate d-inline-block" style="max-width: 300px;">${fn:escapeXml(a.description)}</span>
                                                        </c:if>
                                                    </div>
                                                </div>
                                            </td>
                                            <td>
                                                <span class="badge bg-light text-dark border text-capitalize px-3 py-2">${a.type}</span>
                                            </td>
                                            <td class="text-muted small">${a.formattedDate}</td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${a.status == 'approved' || a.status == 'verified'}">
                                                        <div class="d-flex flex-column align-items-start gap-1">
                                                            <span class="badge bg-success bg-opacity-10 text-success rounded-pill px-3">Approved</span>
                                                            <c:if test="${a.activityPoints > 0 and (a.status == 'approved' or a.status == 'verified')}">
                                                                <span class="small fw-bold text-success"><i class="bi bi-star-fill text-warning me-1"></i>+${a.activityPoints} pts</span>
                                                            </c:if>
                                                        </div>
                                                    </c:when>
                                                    <c:when test="${a.status == 'forwarded'}">
                                                        <span class="badge bg-info bg-opacity-10 text-info rounded-pill px-3">Forwarded</span>
                                                    </c:when>
                                                    <c:when test="${a.status == 'rejected'}">
                                                        <span class="badge bg-danger bg-opacity-10 text-danger rounded-pill px-3">Rejected</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-warning bg-opacity-10 text-warning rounded-pill px-3">Pending</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td class="text-center">
                                                <c:choose>
                                                    <c:when test="${not empty a.fileName}">
                                                        <a href="${pageContext.request.contextPath}/files/certificate?id=${a.id}"
                                                           class="btn btn-sm btn-outline-success d-inline-flex align-items-center gap-1" title="Download ${fn:escapeXml(a.fileName)}">
                                                            <i class="bi bi-download"></i>
                                                            <span class="d-none d-md-inline">${fn:escapeXml(a.fileName)}</span>
                                                        </a>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="text-muted small">No file</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <tr>
                                        <td colspan="5" class="text-center py-5 text-muted">
                                            <div class="mb-3"><i class="bi bi-inbox fs-1 text-light"></i></div>
                                            <h6 class="fw-semibold text-dark">No certificates in this category</h6>
                                            <p class="small mb-0">Upload achievements under this category to see them here.</p>
                                        </td>
                                    </tr>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Back Button -->
            <div class="mt-4">
                <a href="${pageContext.request.contextPath}/categories" class="btn btn-outline-secondary d-inline-flex align-items-center gap-2">
                    <i class="bi bi-arrow-left"></i> Back to Categories
                </a>
            </div>
        </main>

        <jsp:include page="includes/footer.jsp" />
