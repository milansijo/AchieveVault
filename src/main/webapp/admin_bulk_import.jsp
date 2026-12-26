<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bulk Import - Admin | AchieveVault</title>
    <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/favicon.svg">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <jsp:include page="includes/header.jsp" />
    <jsp:include page="includes/sidebar.jsp" />

            <main class="col-md-9 ms-sm-auto col-lg-10 px-3 px-md-4 py-4 main-content cb-main-content">
                <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
                    <h1 class="h2 cb-page-title">Bulk Import Accounts</h1>
                </div>

                <c:if test="${not empty param.success}">
                    <div class="alert alert-success alert-dismissible fade show shadow-sm" role="alert">
                        <i class="bi bi-check-circle-fill me-2"></i>
                        Successfully created <strong>${fn:escapeXml(param.count)}</strong> account(s).
                        <c:if test="${param.type == 'student'}">
                            <hr>
                            <small><i class="bi bi-info-circle"></i> Reminder: Bulk created students are currently ungrouped. They must be manually assigned to student groups before they can use the system effectively.</small>
                        </c:if>
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                </c:if>

                <c:if test="${not empty param.error}">
                    <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
                        <i class="bi bi-exclamation-triangle-fill me-2"></i> ${fn:escapeXml(param.error)}
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                </c:if>

                <c:if test="${not empty requestScope.importErrors}">
                    <div class="alert alert-danger shadow-sm">
                        <h5 class="alert-heading"><i class="bi bi-exclamation-circle-fill me-2"></i> Import Failed</h5>
                        <p class="mb-2">The following errors were found in your Excel file. No accounts were created.</p>
                        <hr>
                        <ul class="mb-0 text-start" style="max-height: 200px; overflow-y: auto;">
                            <c:forEach var="err" items="${requestScope.importErrors}">
                                <li>${err}</li>
                            </c:forEach>
                        </ul>
                    </div>
                </c:if>

                <div class="row g-4">
                    <!-- Students Import -->
                    <div class="col-md-6">
                        <div class="card border-0 shadow-sm h-100">
                            <div class="card-header bg-white border-bottom-0 pt-4 pb-0 px-4">
                                <h5 class="card-title fw-bold text-primary mb-0"><i class="bi bi-mortarboard me-2"></i> Import Students</h5>
                            </div>
                            <div class="card-body p-4">
                                <p class="text-muted small mb-4">Upload an Excel file to bulk create student accounts. Passwords can be specified in the sheet, or left blank to be auto-generated.</p>
                                
                                <a href="${pageContext.request.contextPath}/admin/bulk-import?action=template&type=student" class="btn btn-outline-primary mb-4 w-100">
                                    <i class="bi bi-download me-2"></i> Download Student Template
                                </a>

                                <form action="${pageContext.request.contextPath}/admin/bulk-import" method="post" enctype="multipart/form-data">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                    <input type="hidden" name="type" value="student">
                                    <div class="mb-3">
                                        <label for="studentFile" class="form-label fw-semibold">Upload Data File (.xlsx)</label>
                                        <input class="form-control" type="file" id="studentFile" name="file" accept=".xlsx" required>
                                    </div>
                                    <button type="submit" class="btn btn-primary w-100">
                                        <i class="bi bi-upload me-2"></i> Upload Students
                                    </button>
                                </form>
                            </div>
                        </div>
                    </div>

                    <!-- Teachers Import -->
                    <div class="col-md-6">
                        <div class="card border-0 shadow-sm h-100">
                            <div class="card-header bg-white border-bottom-0 pt-4 pb-0 px-4">
                                <h5 class="card-title fw-bold text-success mb-0"><i class="bi bi-person-workspace me-2"></i> Import Teachers</h5>
                            </div>
                            <div class="card-body p-4">
                                <p class="text-muted small mb-4">Upload an Excel file to bulk create teacher accounts. Passwords can be specified in the sheet, or left blank to be auto-generated.</p>
                                
                                <a href="${pageContext.request.contextPath}/admin/bulk-import?action=template&type=teacher" class="btn btn-outline-success mb-4 w-100">
                                    <i class="bi bi-download me-2"></i> Download Teacher Template
                                </a>

                                <form action="${pageContext.request.contextPath}/admin/bulk-import" method="post" enctype="multipart/form-data">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                    <input type="hidden" name="type" value="teacher">
                                    <div class="mb-3">
                                        <label for="teacherFile" class="form-label fw-semibold">Upload Data File (.xlsx)</label>
                                        <input class="form-control" type="file" id="teacherFile" name="file" accept=".xlsx" required>
                                    </div>
                                    <button type="submit" class="btn btn-success w-100">
                                        <i class="bi bi-upload me-2"></i> Upload Teachers
                                    </button>
                                </form>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
    <jsp:include page="includes/footer.jsp" />
