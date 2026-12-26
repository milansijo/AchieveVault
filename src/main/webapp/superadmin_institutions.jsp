<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Institution Management - AchieveVault</title>
  <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/favicon.svg">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css" rel="stylesheet">
  <link href="${pageContext.request.contextPath}/css/style.css?v=2.0" rel="stylesheet">
</head>
<body class="bg-light">

<div class="d-flex" id="wrapper">
  <jsp:include page="includes/sidebar.jsp" />

  <div id="page-content-wrapper" class="w-100">
    <jsp:include page="includes/header.jsp" />

    <div class="container-fluid py-4 px-4">
      <div class="d-flex justify-content-between align-items-center mb-4">
        <h3 class="fw-bold mb-0"><i class="bi bi-building me-2"></i>Institution Management</h3>
        <button type="button" class="btn btn-primary shadow-sm" data-bs-toggle="modal" data-bs-target="#addInstitutionModal">
          <i class="bi bi-plus-lg me-1"></i> Add Institution
        </button>
      </div>

      <c:if test="${param.success == 'added'}">
        <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert">
          <i class="bi bi-check-circle-fill me-2"></i> Institution successfully added.
          <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
      </c:if>
      <c:if test="${param.success == 'deleted'}">
        <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert">
          <i class="bi bi-check-circle-fill me-2"></i> Institution successfully deleted.
          <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
      </c:if>
      <c:if test="${param.error == 'duplicate'}">
        <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert">
          <i class="bi bi-exclamation-triangle-fill me-2"></i> An institution with that name already exists.
          <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
      </c:if>
      <c:if test="${param.error == 'empty'}">
        <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert">
          <i class="bi bi-exclamation-triangle-fill me-2"></i> Institution name cannot be empty.
          <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
      </c:if>
      <c:if test="${param.error == 'delete_failed'}">
        <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert">
          <i class="bi bi-exclamation-triangle-fill me-2"></i> Failed to delete institution. Please try again.
          <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
      </c:if>

      <div class="card border-0 shadow-sm">
        <div class="card-body p-0">
          <div class="table-responsive">
          <table class="table table-hover align-middle mb-0">
            <thead class="table-light">
              <tr>
                <th class="ps-4">Institution Name</th>
                <th>Created At</th>
                <th class="text-end pe-4">Actions</th>
              </tr>
            </thead>
            <tbody>
              <c:forEach var="inst" items="${institutions}">
                <tr>
                  <td class="ps-4 fw-semibold">
                    <i class="bi bi-building me-2 text-primary"></i>${fn:escapeXml(inst.name)}
                  </td>
                  <td class="text-muted">${inst.createdAt}</td>
                  <td class="text-end pe-4">
                    <div class="d-flex justify-content-end gap-2">
                      <a href="${pageContext.request.contextPath}/superadmin/departments?institutionId=${inst.id}" class="btn btn-sm btn-outline-primary">
                        <i class="bi bi-diagram-3 me-1"></i>Departments
                      </a>
                      <form action="${pageContext.request.contextPath}/superadmin/institutions" method="POST" class="d-inline">
                        <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                        <input type="hidden" name="id" value="${inst.id}">
                        <input type="hidden" name="action" value="delete">
                        <button type="button" class="btn btn-sm btn-outline-danger" data-bs-toggle="modal" data-bs-target="#deleteInstModal${inst.id}">
                          <i class="bi bi-trash"></i> Delete
                        </button>
                        
                        <!-- Delete Confirmation Modal -->
                        <div class="modal fade text-start" id="deleteInstModal${inst.id}" tabindex="-1" aria-labelledby="deleteInstModalLabel${inst.id}" aria-hidden="true">
                            <div class="modal-dialog modal-dialog-centered">
                                <div class="modal-content border-0 shadow">
                                    <div class="modal-header border-bottom-0 pb-0">
                                        <h5 class="modal-title fw-bold text-danger" id="deleteInstModalLabel${inst.id}">
                                            <i class="bi bi-exclamation-triangle-fill me-2"></i> Delete Institution
                                        </h5>
                                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                    </div>
                                    <div class="modal-body">
                                        Are you sure you want to delete the institution <strong>"<c:out value="${inst.name}" />"</strong>?
                                        <br>
                                        <span class="text-muted small">This action cannot be undone.</span>
                                    </div>
                                    <div class="modal-footer border-top-0 pt-0">
                                        <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancel</button>
                                        <button type="submit" class="btn btn-danger">Yes, Delete It</button>
                                    </div>
                                </div>
                            </div>
                        </div>
                      </form>
                    </div>
                  </td>
                </tr>
              </c:forEach>
              <c:if test="${empty institutions}">
                <tr>
                  <td colspan="3" class="text-center py-4 text-muted">
                    <i class="bi bi-info-circle me-1"></i> No institutions found. Add an institution to get started.
                  </td>
                </tr>
              </c:if>
            </tbody>
          </table>
          </div>
        </div>
      </div>
    </div>
  </div>
</div>

<!-- Add Institution Modal -->
<div class="modal fade" id="addInstitutionModal" tabindex="-1" aria-labelledby="addInstitutionModalLabel" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content border-0 shadow">
      <div class="modal-header border-bottom-0 pb-0">
        <h5 class="modal-title fw-bold" id="addInstitutionModalLabel">Add New Institution</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>
      <form action="${pageContext.request.contextPath}/superadmin/institutions" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
        <div class="modal-body">
          <input type="hidden" name="action" value="add">
          <div class="mb-3">
            <label for="name" class="form-label fw-semibold">Institution / University Name</label>
            <input type="text" class="form-control" id="name" name="name" placeholder="e.g. University of Mumbai" required>
          </div>
        </div>
        <div class="modal-footer border-top-0 pt-0">
          <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button>
          <button type="submit" class="btn btn-primary px-4">Add Institution</button>
        </div>
      </form>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
