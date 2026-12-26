<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <jsp:include page="includes/header.jsp" />
    <jsp:include page="includes/sidebar.jsp" />

    <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content pb-5">

        <div
            class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
            <div>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb mb-1 small text-muted">
                        <li class="breadcrumb-item"><a href="categories" class="text-decoration-none">Categories</a>
                        </li>
                        <li class="breadcrumb-item active" aria-current="page">Edit Category</li>
                    </ol>
                </nav>
                <h1 class="h2 fw-bold" style="color: var(--jm-dark-blue);">Edit Category</h1>
            </div>
        </div>

        <div class="card p-4 border-0 shadow-sm mx-auto" style="max-width: 600px;">
            <form action="categories" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="id" value="${category.id}">

                <div class="mb-3">
                    <label for="name" class="form-label fw-semibold small text-dark">Category Name <span
                            class="text-danger">*</span></label>
                    <input type="text" class="form-control" id="name" name="name" value="${fn:escapeXml(category.name)}" required>
                </div>

                <div class="mb-3">
                    <label for="type" class="form-label fw-semibold small text-dark">Category Type <span
                            class="text-danger">*</span></label>
                    <select class="form-select" id="type" name="type" required>
                        <option value="academic" ${category.type=='academic' ? 'selected' : '' }>Academic</option>
                        <option value="extracurricular" ${category.type=='extracurricular' ? 'selected' : '' }>
                            Extracurricular</option>
                        <option value="professional" ${category.type=='professional' ? 'selected' : '' }>Professional
                        </option>
                    </select>
                </div>

                <div class="mb-4">
                    <label for="icon" class="form-label fw-semibold small text-dark">Icon / Label</label>
                    <div class="input-group">
                        <span class="input-group-text bg-white"><i class="bi ${fn:escapeXml(category.icon)}"></i></span>
                        <input type="text" class="form-control" id="icon" name="icon" value="${fn:escapeXml(category.icon)}">
                    </div>
                </div>

                <hr class="text-muted mb-4">

                <div class="d-flex justify-content-end gap-2">
                    <a href="categories" class="btn btn-light border px-4">Cancel</a>
                    <button type="submit" class="btn btn-primary px-4 fw-semibold">Save Changes</button>
                </div>
            </form>
        </div>
    </main>

    <jsp:include page="includes/footer.jsp" />