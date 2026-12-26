<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
        <jsp:include page="includes/header.jsp" />
        <jsp:include page="includes/sidebar.jsp" />

        <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content pb-5">

            <div
                class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
                <h1 class="h2 fw-bold" style="color: var(--jm-dark-blue);">Categories</h1>
            </div>

            <!-- Category Cards Grid -->
            <div class="row row-cols-1 row-cols-md-2 row-cols-lg-3 row-cols-xl-4 g-4">
                <c:choose>
                    <c:when test="${not empty categories}">
                        <!-- All Certifications Card -->
                        <div class="col">
                            <a href="${pageContext.request.contextPath}/categories?action=viewAll"
                               class="text-decoration-none">
                                <div class="card h-100 p-4 border-0 shadow-sm category-card"
                                     style="transition: all 0.3s ease; cursor: pointer; background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);">
                                    <div class="d-flex align-items-center mb-3">
                                        <div class="bg-dark bg-opacity-10 text-dark rounded d-flex align-items-center justify-content-center me-3"
                                             style="width: 48px; height: 48px;">
                                            <i class="bi bi-collection fs-4"></i>
                                        </div>
                                        <div>
                                            <h6 class="mb-0 fw-bold text-dark">All Certifications</h6>
                                            <span class="badge bg-secondary text-white border text-capitalize mt-1">Overview</span>
                                        </div>
                                    </div>
                                    <div class="d-flex justify-content-between align-items-center mt-auto pt-3 border-top border-secondary border-opacity-25">
                                        <div>
                                            <span class="fs-4 fw-bold text-dark">
                                                ${totalCertifications != null ? totalCertifications : 0}
                                            </span>
                                            <span class="text-muted small ms-1">certificates</span>
                                        </div>
                                        <i class="bi bi-chevron-right text-muted"></i>
                                    </div>
                                </div>
                            </a>
                        </div>
                        
                        <!-- Dynamic Categories -->
                        <c:forEach var="c" items="${categories}">
                            <div class="col">
                                <a href="${pageContext.request.contextPath}/categories?action=view&id=${c.id}"
                                   class="text-decoration-none">
                                    <div class="card h-100 p-4 border-0 shadow-sm category-card"
                                         style="transition: all 0.3s ease; cursor: pointer;">
                                        <div class="d-flex align-items-center mb-3">
                                            <div class="bg-primary bg-opacity-10 text-primary rounded d-flex align-items-center justify-content-center me-3"
                                                 style="width: 48px; height: 48px;">
                                                <i class="bi ${fn:escapeXml(c.icon)} fs-4"></i>
                                            </div>
                                            <div>
                                                <h6 class="mb-0 fw-bold text-dark">${fn:escapeXml(c.name)}</h6>
                                                <span class="badge bg-light text-dark border text-capitalize mt-1">${c.type}</span>
                                            </div>
                                        </div>
                                        <div class="d-flex justify-content-between align-items-center mt-auto pt-3 border-top">
                                            <div>
                                                <span class="fs-4 fw-bold" style="color: var(--jm-dark-blue);">
                                                    ${fn:escapeXml(categoryCounts[c.name] != null ? categoryCounts[c.name] : 0)}
                                                </span>
                                                <span class="text-muted small ms-1">certificates</span>
                                            </div>
                                            <i class="bi bi-chevron-right text-muted"></i>
                                        </div>
                                    </div>
                                </a>
                            </div>
                        </c:forEach>
                    </c:when>
                    <c:otherwise>
                        <div class="col-12">
                            <div class="text-center py-5 text-muted">
                                <i class="bi bi-tags fs-1 d-block mb-3 text-light"></i>
                                <h5 class="fw-semibold text-dark">No categories found</h5>
                                <p class="small">Categories will appear here once configured.</p>
                            </div>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </main>

        <style>
            .category-card:hover {
                transform: translateY(-4px);
                box-shadow: 0 8px 25px rgba(0,0,0,0.1) !important;
            }
        </style>

        <jsp:include page="includes/footer.jsp" />