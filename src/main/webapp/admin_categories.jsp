<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<jsp:include page="includes/header.jsp" />
<jsp:include page="includes/sidebar.jsp" />

<main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content pb-5">
<%
  String[] iconList = {
    "bi-trophy", "bi-star", "bi-award", "bi-medal", "bi-bookmark-star",
    "bi-lightning", "bi-briefcase", "bi-book", "bi-laptop", "bi-code-slash",
    "bi-palette", "bi-music-note-beamed", "bi-camera", "bi-controller", "bi-globe",
    "bi-people", "bi-megaphone", "bi-heart", "bi-shield-check", "bi-check-circle",
    "bi-gem", "bi-activity", "bi-journal-check", "bi-lightbulb", "bi-mic",
    "bi-flag", "bi-cup-hot", "bi-building", "bi-cash-coin", "bi-graph-up-arrow", "bi-tag", "bi-journal-text"
  };
  request.setAttribute("iconList", iconList);
%>
<style>
.icon-picker-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(42px, 1fr));
    gap: 8px;
    max-height: 160px;
    overflow-y: auto;
    padding: 4px;
}
.icon-picker-item input[type="radio"] {
    display: none;
}
.icon-picker-item label {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 42px;
    height: 42px;
    border: 1px solid #dee2e6;
    border-radius: 6px;
    cursor: pointer;
    transition: all 0.2s;
    color: #6c757d;
    margin-bottom: 0;
}
.icon-picker-item input[type="radio"]:checked + label {
    background-color: var(--cb-primary, #0d6efd);
    color: white;
    border-color: var(--cb-primary, #0d6efd);
}
.icon-picker-item label:hover {
    background-color: #f8f9fa;
    color: var(--cb-primary, #0d6efd);
}
.icon-picker-item input[type="radio"]:checked + label:hover {
    background-color: var(--cb-primary, #0d6efd);
    color: white;
}
.icon-picker-grid::-webkit-scrollbar {
    width: 6px;
}
.icon-picker-grid::-webkit-scrollbar-track {
    background: #f1f1f1; 
    border-radius: 4px;
}
.icon-picker-grid::-webkit-scrollbar-thumb {
    background: #c1c1c1; 
    border-radius: 4px;
}
.icon-picker-grid::-webkit-scrollbar-thumb:hover {
    background: #a8a8a8; 
}
</style>
  <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
    <div>
      <nav aria-label="breadcrumb">
        <ol class="breadcrumb mb-1 small text-muted">
          <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/dashboard" class="text-decoration-none">Dashboard</a></li>
          <li class="breadcrumb-item active" aria-current="page">Achievement Categories</li>
        </ol>
      </nav>
      <h1 class="h2 fw-bold" style="color: var(--cb-dark);">
        <i class="bi bi-tags me-2 text-primary"></i>Achievement Categories
      </h1>
      <p class="text-muted mb-0 small">Manage achievement categories and assign types for your institution</p>
    </div>
    <button class="btn btn-primary btn-sm px-3" data-bs-toggle="modal" data-bs-target="#createCategoryModal">
      <i class="bi bi-plus-circle me-1"></i> Add Category
    </button>
  </div>

  <!-- Messages -->
  <c:if test="${not empty param.error}">
    <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-exclamation-triangle-fill me-2"></i>
      <c:choose>
        <c:when test="${param.error == 'creation_failed'}">Failed to create category.</c:when>
        <c:when test="${param.error == 'update_failed'}">Failed to update category.</c:when>
        <c:when test="${param.error == 'delete_failed'}">Failed to delete category (it may be in use).</c:when>
        <c:when test="${param.error == 'unauthorized'}">You are not authorized to modify this category.</c:when>
        <c:otherwise>${fn:escapeXml(param.error)}</c:otherwise>
      </c:choose>
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  </c:if>
  <c:if test="${not empty param.success}">
    <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill me-2"></i>
      <c:choose>
        <c:when test="${param.success == 'created'}">Category created successfully!</c:when>
        <c:when test="${param.success == 'updated'}">Category updated successfully!</c:when>
        <c:when test="${param.success == 'deleted'}">Category deleted successfully!</c:when>
      </c:choose>
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  </c:if>

  <!-- Categories List -->
  <div class="card border-0 shadow-sm" style="border-radius: var(--cb-radius);">
    <div class="card-body p-0">
      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0" style="font-size: 0.95rem;">
          <thead class="table-light">
            <tr>
              <th class="py-3 px-4 fw-semibold text-muted">Category Name</th>
              <th class="py-3 px-4 fw-semibold text-muted">Type</th>
              <th class="py-3 px-4 fw-semibold text-muted text-center">Icon</th>
              <th class="py-3 px-4 fw-semibold text-muted text-end">Actions</th>
            </tr>
          </thead>
          <tbody>
            <c:choose>
              <c:when test="${empty categories}">
                <tr>
                  <td colspan="4" class="text-center py-5">
                    <div class="text-muted">
                      <i class="bi bi-tags fs-1 d-block mb-3"></i>
                      <h5 class="fw-semibold text-dark">No categories found</h5>
                      <p class="mb-0">Click "Add Category" to create your first achievement category.</p>
                    </div>
                  </td>
                </tr>
              </c:when>
              <c:otherwise>
                <c:forEach var="cat" items="${categories}">
                  <tr>
                    <td class="px-4 py-3 fw-semibold text-dark">${fn:escapeXml(cat.name)}</td>
                    <td class="px-4 py-3">
                      <c:choose>
                        <c:when test="${cat.type == 'academic'}"><span class="badge bg-primary bg-opacity-10 text-primary">Academic</span></c:when>
                        <c:when test="${cat.type == 'extracurricular'}"><span class="badge bg-success bg-opacity-10 text-success">Extracurricular</span></c:when>
                        <c:when test="${cat.type == 'professional'}"><span class="badge bg-warning bg-opacity-10 text-warning">Professional</span></c:when>
                        <c:otherwise><span class="badge bg-secondary bg-opacity-10 text-secondary">${cat.type}</span></c:otherwise>
                      </c:choose>
                    </td>
                    <td class="px-4 py-3 text-center">
                      <i class="bi ${fn:escapeXml(cat.icon)} fs-5 text-muted"></i>
                    </td>
                    <td class="px-4 py-3 text-end">
                      <div class="d-flex justify-content-end gap-1">
                        <button type="button" class="btn btn-sm btn-outline-primary" data-bs-toggle="modal" data-bs-target="#editCategoryModal${cat.id}">
                          <i class="bi bi-pencil"></i>
                        </button>
                        <form action="${pageContext.request.contextPath}/admin/categories" method="POST" class="d-inline">
                          <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                          <input type="hidden" name="action" value="delete">
                          <input type="hidden" name="id" value="${cat.id}">
                          <button type="button" class="btn btn-sm btn-outline-danger" data-bs-toggle="modal" data-bs-target="#deleteCategoryModal${cat.id}" title="Delete">
                            <i class="bi bi-trash"></i>
                          </button>
                          
                          <!-- Delete Confirmation Modal -->
                          <div class="modal fade text-start" id="deleteCategoryModal${cat.id}" tabindex="-1" aria-labelledby="deleteCategoryModalLabel${cat.id}" aria-hidden="true">
                              <div class="modal-dialog modal-dialog-centered">
                                  <div class="modal-content border-0 shadow">
                                      <div class="modal-header border-bottom-0 pb-0">
                                          <h5 class="modal-title fw-bold text-danger" id="deleteCategoryModalLabel${cat.id}">
                                              <i class="bi bi-exclamation-triangle-fill me-2"></i> Delete Category
                                          </h5>
                                          <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                      </div>
                                      <div class="modal-body text-wrap text-start text-dark">
                                          <p>Are you sure you want to delete the category <strong>"<c:out value="${cat.name}" />"</strong>?</p>
                                          <p class="mb-0 text-danger small">WARNING: Deleting this category may fail if student achievements are still linked to it. If no achievements use this category, it will be permanently removed.</p>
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

                  <!-- Edit Category Modal -->
                  <div class="modal fade" id="editCategoryModal${cat.id}" tabindex="-1">
                    <div class="modal-dialog">
                      <div class="modal-content border-0 shadow">
                        <div class="modal-header border-0">
                          <h5 class="modal-title fw-bold"><i class="bi bi-pencil me-2 text-primary"></i>Edit Category</h5>
                          <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                        </div>
                        <form action="${pageContext.request.contextPath}/admin/categories" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                          <input type="hidden" name="action" value="edit">
                          <input type="hidden" name="id" value="${cat.id}">
                          <div class="modal-body">
                            <div class="mb-3">
                              <label class="form-label fw-semibold">Category Name <span class="text-danger">*</span></label>
                              <input type="text" class="form-control" name="name" value="${fn:escapeXml(cat.name)}" required>
                            </div>
                            <div class="mb-3">
                              <label class="form-label fw-semibold">Achievement Type <span class="text-danger">*</span></label>
                              <select class="form-select" name="type" required>
                                <option value="academic" ${cat.type == 'academic' ? 'selected' : ''}>Academic</option>
                                <option value="extracurricular" ${cat.type == 'extracurricular' ? 'selected' : ''}>Extracurricular</option>
                                <option value="professional" ${cat.type == 'professional' ? 'selected' : ''}>Professional</option>
                              </select>
                            </div>
                            <div class="mb-3">
                              <label class="form-label fw-semibold">Icon <span class="text-danger">*</span></label>
                              <div class="icon-picker-grid">
                                <c:forEach var="iconClass" items="${iconList}">
                                  <div class="icon-picker-item">
                                    <input type="radio" name="icon" id="edit_icon_${cat.id}_${iconClass}" value="${iconClass}" ${fn:escapeXml(cat.icon == iconClass || (empty cat.icon && iconClass == 'bi-tag') ? 'checked' : '')} required>
                                    <label for="edit_icon_${cat.id}_${iconClass}" title="${iconClass}">
                                      <i class="bi ${iconClass} fs-5"></i>
                                    </label>
                                  </div>
                                </c:forEach>
                              </div>
                            </div>
                          </div>
                          <div class="modal-footer border-0">
                            <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
                            <button type="submit" class="btn btn-primary">Save Changes</button>
                          </div>
                        </form>
                      </div>
                    </div>
                  </div>
                </c:forEach>
              </c:otherwise>
            </c:choose>
          </tbody>
        </table>
      </div>
    </div>
  </div>

  <!-- Create Category Modal -->
  <div class="modal fade" id="createCategoryModal" tabindex="-1">
    <div class="modal-dialog">
      <div class="modal-content border-0 shadow">
        <div class="modal-header border-0">
          <h5 class="modal-title fw-bold"><i class="bi bi-plus-circle me-2 text-primary"></i>Add New Category</h5>
          <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
        </div>
        <form action="${pageContext.request.contextPath}/admin/categories" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
          <input type="hidden" name="action" value="create">
          <div class="modal-body">
            <div class="mb-3">
              <label class="form-label fw-semibold">Category Name <span class="text-danger">*</span></label>
              <input type="text" class="form-control" name="name" placeholder="e.g., Technical Events" required>
            </div>
            <div class="mb-3">
              <label class="form-label fw-semibold">Achievement Type <span class="text-danger">*</span></label>
              <select class="form-select" name="type" required>
                <option value="">Select Type...</option>
                <option value="academic">Academic</option>
                <option value="extracurricular">Extracurricular</option>
                <option value="professional">Professional</option>
              </select>
            </div>
            <div class="mb-3">
              <label class="form-label fw-semibold">Icon <span class="text-danger">*</span></label>
              <div class="icon-picker-grid">
                <c:forEach var="iconClass" items="${iconList}">
                  <div class="icon-picker-item">
                    <input type="radio" name="icon" id="create_icon_${iconClass}" value="${iconClass}" ${iconClass == 'bi-tag' ? 'checked' : ''} required>
                    <label for="create_icon_${iconClass}" title="${iconClass}">
                      <i class="bi ${iconClass} fs-5"></i>
                    </label>
                  </div>
                </c:forEach>
              </div>
            </div>
          </div>
          <div class="modal-footer border-0">
            <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
            <button type="submit" class="btn btn-primary"><i class="bi bi-plus-circle me-1"></i> Add Category</button>
          </div>
        </form>
      </div>
    </div>
  </div>

</main>
<jsp:include page="includes/footer.jsp" />
