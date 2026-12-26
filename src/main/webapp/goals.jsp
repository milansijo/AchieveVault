<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
        <jsp:include page="includes/header.jsp" />
        <jsp:include page="includes/sidebar.jsp" />

        <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content pb-5">

            <div
                class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
                <h1 class="h2 fw-bold" style="color: var(--jm-dark-blue);">Achievement Goals</h1>
                <div class="btn-toolbar mb-2 mb-md-0">
                    <a href="goals?action=add" class="btn btn-sm btn-primary d-flex align-items-center gap-2">
                        <i class="bi bi-plus-lg"></i> Add New Goal
                    </a>
                </div>
            </div>

            <div class="row g-4">
                <c:choose>
                    <c:when test="${not empty goals}">
                        <c:forEach var="g" items="${goals}">
                            <div class="col-md-6 col-lg-4">
                                <div class="card h-100 border-0 shadow-sm ${g.completed ? 'bg-light' : ''}">
                                    <div class="card-body">
                                        <div class="d-flex justify-content-between align-items-start mb-3">
                                            <div class="badge bg-light text-dark border"><i
                                                    class="bi ${fn:escapeXml(g.category != null ? g.category.icon : 'bi-tag')} me-1"></i> ${fn:escapeXml(g.category != null ? g.category.name : 'Uncategorized')}</div>
                                            <div class="dropdown">
                                                <button
                                                    class="btn btn-sm btn-link text-muted p-0 text-decoration-none dropdown-toggle"
                                                    type="button" data-bs-toggle="dropdown" aria-expanded="false">
                                                    <i class="bi bi-three-dots-vertical"></i>
                                                </button>
                                                <ul class="dropdown-menu dropdown-menu-end shadow-sm border-0 text-sm">
                                                    <li><a class="dropdown-item" href="goals?action=edit&id=${g.id}"><i
                                                                class="bi bi-pencil me-2 text-primary"></i> Edit</a>
                                                    </li>
                                                    <c:if test="${!g.completed}">
                                                        <li><a class="dropdown-item" href="#" data-bs-toggle="modal"
                                                                data-bs-target="#progressModal${g.id}"><i
                                                                    class="bi bi-arrow-up-circle me-2 text-info"></i>
                                                                Update Progress</a></li>
                                                        <li>
                                                            <form action="goals" method="POST" class="m-0">
                                                                <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                                                <input type="hidden" name="action" value="complete">
                                                                <input type="hidden" name="id" value="${g.id}">
                                                                <button type="submit" class="dropdown-item">
                                                                    <i class="bi bi-check-circle me-2 text-success"></i>
                                                                    Mark Complete
                                                                </button>
                                                            </form>
                                                        </li>
                                                    </c:if>
                                                    <li>
                                                        <hr class="dropdown-divider">
                                                    </li>
                                                    <li><a class="dropdown-item text-danger"
                                                            href="#" data-bs-toggle="modal" data-bs-target="#deleteGoalModal${g.id}"><i
                                                                class="bi bi-trash me-2"></i> Delete</a></li>
                                                </ul>
                                            </div>
                                        </div>

                                        <h5
                                            class="card-title fw-bold mb-1 ${g.completed ? 'text-muted text-decoration-line-through' : ''}">
                                            <c:out value="${g.name}" /></h5>
                                        <p class="card-text text-muted small mb-3">Target:
                                            <strong><c:out value="${g.targetMilestone}" /></strong></p>

                                        <div class="mb-2 d-flex justify-content-between small">
                                            <span class="fw-semibold">Progress</span>
                                            <span class="text-primary fw-bold">${g.currentProgress}%</span>
                                        </div>
                                        <div class="progress mb-3" style="height: 8px;">
                                            <div class="progress-bar ${g.completed ? 'bg-success' : ''}"
                                                role="progressbar" style="width: ${g.currentProgress}%"
                                                aria-valuenow="${g.currentProgress}" aria-valuemin="0"
                                                aria-valuemax="100"></div>
                                        </div>

                                        <div class="d-flex align-items-center text-muted small">
                                            <i class="bi bi-calendar3 me-2"></i> Deadline: ${g.formattedTargetDate}
                                        </div>
                                    </div>
                                </div>

                                <!-- Progress Update Modal -->
                                <div class="modal fade" id="progressModal${g.id}" tabindex="-1" aria-hidden="true">
                                    <div class="modal-dialog modal-dialog-centered modal-sm">
                                        <div class="modal-content border-0 shadow">
                                            <div class="modal-header border-bottom-0 pb-0">
                                                <h5 class="modal-title fw-bold">Update Progress</h5>
                                                <button type="button" class="btn-close" data-bs-dismiss="modal"
                                                    aria-label="Close"></button>
                                            </div>
                                            <form action="goals" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                                <div class="modal-body">
                                                    <input type="hidden" name="action" value="updateProgress">
                                                    <input type="hidden" name="id" value="${g.id}">
                                                    <label class="form-label small fw-semibold">Current Progress
                                                        (%)</label>
                                                    <input type="number" name="currentProgress" class="form-control"
                                                        value="${g.currentProgress}" min="0" max="100" required>
                                                </div>
                                                <div class="modal-footer border-top-0 pt-0">
                                                    <button type="submit"
                                                        class="btn btn-sm btn-primary w-100">Save</button>
                                                </div>
                                            </form>
                                        </div>
                                    </div>
                                </div>

                                <!-- Delete Confirmation Modal -->
                                <div class="modal fade text-start" id="deleteGoalModal${g.id}" tabindex="-1" aria-hidden="true">
                                    <div class="modal-dialog modal-dialog-centered">
                                        <div class="modal-content border-0 shadow">
                                            <div class="modal-header border-bottom-0 pb-0">
                                                <h5 class="modal-title fw-bold text-danger">
                                                    <i class="bi bi-exclamation-triangle-fill me-2"></i> Delete Goal
                                                </h5>
                                                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                            </div>
                                            <div class="modal-body text-wrap text-start text-dark" style="white-space: normal;">
                                                <p>Are you sure you want to delete the goal <strong>"<c:out value="${g.name}" />"</strong>?</p>
                                            </div>
                                            <div class="modal-footer border-top-0 pt-0">
                                                <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancel</button>
                                                <form action="goals" method="POST" class="d-inline">
                                                    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="id" value="${g.id}">
                                                    <button type="submit" class="btn btn-danger">Yes, Delete It</button>
                                                </form>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                            </div>
                        </c:forEach>
                    </c:when>
                    <c:otherwise>
                        <div class="col-12 text-center py-5">
                            <div class="mb-3"><i class="bi bi-bullseye fs-1 text-light"></i></div>
                            <h5 class="fw-semibold text-dark">No Goals Set Yet</h5>
                            <p class="text-muted">Set personal achievement goals to stay on track and get motivated.</p>
                            <a href="goals?action=add" class="btn btn-primary mt-2">Create Your First Goal</a>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </main>

        <jsp:include page="includes/footer.jsp" />