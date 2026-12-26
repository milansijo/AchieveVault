<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
        <jsp:include page="includes/header.jsp" />
        <jsp:include page="includes/sidebar.jsp" />

        <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content pb-5">

            <div
                class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
                <div>
                    <nav aria-label="breadcrumb">
                        <ol class="breadcrumb mb-1 small text-muted">
                            <li class="breadcrumb-item"><a href="goals" class="text-decoration-none">Goals</a></li>
                            <li class="breadcrumb-item active" aria-current="page">Add New</li>
                        </ol>
                    </nav>
                    <h1 class="h2 fw-bold" style="color: var(--jm-dark-blue);">Create Goal</h1>
                </div>
            </div>

            <div class="card p-4 border-0 shadow-sm mx-auto" style="max-width: 600px;">
                <form action="goals" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                    <input type="hidden" name="action" value="insert">

                    <div class="mb-3">
                        <label for="name" class="form-label fw-semibold small text-dark">Goal Name <span
                                class="text-danger">*</span></label>
                        <input type="text" class="form-control" id="name" name="name"
                            placeholder="e.g. Complete 5 Data Science Certifications" required>
                    </div>

                    <div class="mb-3">
                        <label for="targetMilestone" class="form-label fw-semibold small text-dark">Target Milestone
                            <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" id="targetMilestone" name="targetMilestone"
                            placeholder="e.g. 5 Certificates" required>
                    </div>

                    <div class="mb-3">
                        <label for="categoryId" class="form-label fw-semibold small text-dark">Related Category <span
                                class="text-danger">*</span></label>
                        <select class="form-select" id="categoryId" name="categoryId" required>
                            <option value="" disabled selected>Select category link</option>
                            <c:forEach var="c" items="${categories}">
                                <option value="${c.id}">${fn:escapeXml(c.name)}</option>
                            </c:forEach>
                        </select>
                    </div>

                    <div class="mb-4">
                        <label for="targetDate" class="form-label fw-semibold small text-dark">Target Deadline <span
                                class="text-danger">*</span></label>
                        <input type="date" class="form-control" id="targetDate" name="targetDate" required>
                    </div>

                    <hr class="text-muted mb-4">

                    <div class="d-flex justify-content-end gap-2">
                        <a href="goals" class="btn btn-light border px-4">Cancel</a>
                        <button type="submit" class="btn btn-primary px-4 fw-semibold">Save Goal</button>
                    </div>
                </form>
            </div>
        </main>

        <script>
            // Set default date to 3 months from now
            var d = new Date();
            d.setMonth(d.getMonth() + 3);
            document.getElementById('targetDate').valueAsDate = d;
        </script>

        <jsp:include page="includes/footer.jsp" />