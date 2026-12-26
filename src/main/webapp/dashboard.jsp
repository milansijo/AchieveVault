<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib uri="jakarta.tags.core" prefix="c" %>
        <jsp:include page="includes/header.jsp" />

        <jsp:include page="includes/sidebar.jsp" />

        <!-- Main Content Area -->
        <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content pb-5">

            <div
                class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
                <h1 class="h2 fw-bold" style="color: var(--jm-dark-blue);">
                    <c:choose>
                        <c:when test="${userRole == 'teacher'}">Teacher Dashboard</c:when>
                        <c:when test="${userRole == 'academic_admin'}">Academic Admin Dashboard</c:when>
                        <c:otherwise>Dashboard Overview</c:otherwise>
                    </c:choose>
                </h1>
                <c:if test="${userRole != 'teacher' and userRole != 'academic_admin'}">
                <div class="btn-toolbar mb-2 mb-md-0">
                    <a href="${pageContext.request.contextPath}/achievements?action=add"
                        class="btn btn-sm btn-primary d-flex align-items-center gap-2">
                        <i class="bi bi-plus-lg"></i> Add Achievement
                    </a>
                </div>
                </c:if>
            </div>

        <c:choose>
            <%-- ===== TEACHER DASHBOARD ===== --%>
            <c:when test="${userRole == 'teacher'}">
                <!-- Teacher Metric Cards -->
                <div class="row row-cols-1 row-cols-md-3 g-4 mb-4">
                    <!-- Assigned Groups -->
                    <div class="col">
                        <div class="card h-100 p-3">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h6 class="text-muted fw-semibold mb-0">Assigned Groups</h6>
                                <div class="bg-primary bg-opacity-10 p-2 rounded text-primary">
                                    <i class="bi bi-people"></i>
                                </div>
                            </div>
                            <h3 class="fw-bold mb-1">${assignedGroupsCount != null ? assignedGroupsCount : 0}</h3>
                            <div class="small text-muted">Groups assigned to you</div>
                        </div>
                    </div>
                    <!-- Total Students -->
                    <div class="col">
                        <div class="card h-100 p-3">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h6 class="text-muted fw-semibold mb-0">My Students</h6>
                                <div class="bg-info bg-opacity-10 p-2 rounded text-info">
                                    <i class="bi bi-person-badge"></i>
                                </div>
                            </div>
                            <h3 class="fw-bold mb-1 text-info">${totalStudents != null ? totalStudents : 0}</h3>
                            <div class="small text-muted">Students under your care</div>
                        </div>
                    </div>
                    <!-- Pending Review -->
                    <div class="col">
                        <div class="card h-100 p-3">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h6 class="text-muted fw-semibold mb-0">Pending Review</h6>
                                <div class="bg-warning bg-opacity-10 p-2 rounded text-warning">
                                    <i class="bi bi-clock"></i>
                                </div>
                            </div>
                            <h3 class="fw-bold mb-1 text-warning">${pendingCount != null ? pendingCount : 0}</h3>
                            <div class="small text-muted">Awaiting your approval</div>
                        </div>
                    </div>
                </div>

                <div class="row g-4">
                    <div class="col-lg-8">
                        <div class="card p-4">
                            <div class="d-flex justify-content-between align-items-center mb-4">
                                <h5 class="fw-bold mb-0">Recent Pending Submissions</h5>
                                <a href="${pageContext.request.contextPath}/admin/achievements"
                                    class="btn btn-sm btn-link text-decoration-none" style="color: var(--jm-dark-blue);">Review all</a>
                            </div>
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0">
                                    <thead class="table-light text-muted small">
                                        <tr>
                                            <th style="width: 45%;">Student / Title</th>
                                            <th>Category</th>
                                            <th>Date</th>
                                            <th>Status</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:choose>
                                            <c:when test="${not empty recentAchievements}">
                                                <c:forEach var="achievement" items="${recentAchievements}">
                                                    <tr>
                                                        <td>
                                                            <div class="d-flex align-items-center">
                                                                <div class="bg-warning bg-opacity-10 text-warning rounded-circle d-flex align-items-center justify-content-center me-3 flex-shrink-0"
                                                                     style="width: 36px; height: 36px;">
                                                                    <i class="bi bi-file-earmark-text"></i>
                                                                </div>
                                                                <div>
                                                                    <h6 class="mb-0 fw-semibold"><c:out value="${achievement.title}" /></h6>
                                                                    <span class="text-muted small">
                                                                        <c:out value="${not empty achievement.userName ? achievement.userName : 'Unknown Student'}" />
                                                                    </span>
                                                                </div>
                                                            </div>
                                                        </td>
                                                        <td><span class="badge bg-light text-dark border"><c:out value="${achievement.category != null ? achievement.category.name : 'Uncategorized'}" /></span></td>
                                                        <td class="text-muted small">${achievement.formattedDate}</td>
                                                        <td>
                                                            <span class="badge bg-warning bg-opacity-10 text-warning rounded-pill px-3">Pending</span>
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                            </c:when>
                                            <c:otherwise>
                                                <tr>
                                                    <td colspan="4" class="text-center py-4 text-muted">
                                                        <i class="bi bi-inbox fs-3 d-block mb-2"></i>
                                                        No pending submissions to review. All clear!
                                                    </td>
                                                </tr>
                                            </c:otherwise>
                                        </c:choose>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                    <div class="col-lg-4">
                        <div class="card p-4 mb-4">
                            <h5 class="fw-bold mb-3"><i class="bi bi-lightning-charge me-2 text-warning"></i>Quick Actions</h5>
                            <div class="d-grid gap-2">
                                <a href="${pageContext.request.contextPath}/admin/achievements" class="btn btn-primary d-flex align-items-center gap-2">
                                    <i class="bi bi-shield-check"></i> Review Pending
                                </a>
                                <a href="${pageContext.request.contextPath}/teacher/students" class="btn btn-outline-primary d-flex align-items-center gap-2">
                                    <i class="bi bi-people"></i> View My Students
                                </a>
                            </div>
                        </div>
                    </div>
                </div>
            </c:when>

            <%-- ===== ACADEMIC ADMIN DASHBOARD ===== --%>
            <c:when test="${userRole == 'academic_admin'}">
                <div class="row row-cols-1 row-cols-md-2 row-cols-xl-4 g-4 mb-4">
                    <div class="col">
                        <div class="card h-100 p-3">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h6 class="text-muted fw-semibold mb-0">Total Students</h6>
                                <div class="bg-primary bg-opacity-10 p-2 rounded text-primary">
                                    <i class="bi bi-people"></i>
                                </div>
                            </div>
                            <h3 class="fw-bold mb-1">${totalStudents != null ? totalStudents : 0}</h3>
                            <div class="small text-muted">Institution-wide</div>
                        </div>
                    </div>
                    <div class="col">
                        <div class="card h-100 p-3">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h6 class="text-muted fw-semibold mb-0">Total Groups</h6>
                                <div class="bg-info bg-opacity-10 p-2 rounded text-info">
                                    <i class="bi bi-diagram-3"></i>
                                </div>
                            </div>
                            <h3 class="fw-bold mb-1">${groupCount != null ? groupCount : 0}</h3>
                            <div class="small text-muted">Active student groups</div>
                        </div>
                    </div>
                    <div class="col">
                        <div class="card h-100 p-3">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h6 class="text-muted fw-semibold mb-0">Pending Approvals</h6>
                                <div class="bg-warning bg-opacity-10 p-2 rounded text-warning">
                                    <i class="bi bi-clock"></i>
                                </div>
                            </div>
                            <h3 class="fw-bold mb-1 text-warning">${forwardedCount != null ? forwardedCount : 0}</h3>
                            <div class="small text-muted">Awaiting final approval</div>
                        </div>
                    </div>
                    <div class="col">
                        <div class="card h-100 p-3">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h6 class="text-muted fw-semibold mb-0">Approved Achievements</h6>
                                <div class="bg-success bg-opacity-10 p-2 rounded text-success">
                                    <i class="bi bi-check-circle"></i>
                                </div>
                            </div>
                            <h3 class="fw-bold mb-1 text-success">${approvedCount != null ? approvedCount : 0}</h3>
                            <div class="small text-muted">Successfully verified</div>
                        </div>
                    </div>
                </div>

                <div class="row g-4">
                    <div class="col-lg-8">
                        <div class="card p-4">
                            <div class="d-flex justify-content-between align-items-center mb-4">
                                <h5 class="fw-bold mb-0">Forwarded Submissions</h5>
                                <a href="${pageContext.request.contextPath}/admin/achievements"
                                    class="btn btn-sm btn-link text-decoration-none" style="color: var(--jm-dark-blue);">Review all</a>
                            </div>
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0">
                                    <thead class="table-light text-muted small">
                                        <tr>
                                            <th style="width: 45%;">Student / Title</th>
                                            <th>Category</th>
                                            <th>Date</th>
                                            <th>Status</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:choose>
                                            <c:when test="${not empty recentAchievements}">
                                                <c:forEach var="achievement" items="${recentAchievements}">
                                                    <tr>
                                                        <td>
                                                            <div class="d-flex align-items-center">
                                                                <div class="bg-info bg-opacity-10 text-info rounded-circle d-flex align-items-center justify-content-center me-3 flex-shrink-0"
                                                                     style="width: 36px; height: 36px;">
                                                                    <i class="bi bi-file-earmark-text"></i>
                                                                </div>
                                                                <div>
                                                                    <h6 class="mb-0 fw-semibold"><c:out value="${achievement.title}" /></h6>
                                                                    <span class="text-muted small">
                                                                        <c:out value="${not empty achievement.userName ? achievement.userName : 'Unknown Student'}" />
                                                                    </span>
                                                                </div>
                                                            </div>
                                                        </td>
                                                        <td><span class="badge bg-light text-dark border"><c:out value="${achievement.category != null ? achievement.category.name : 'Uncategorized'}" /></span></td>
                                                        <td class="text-muted small">${achievement.formattedDate}</td>
                                                        <td>
                                                            <span class="badge bg-info bg-opacity-10 text-info rounded-pill px-3">Forwarded</span>
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                            </c:when>
                                            <c:otherwise>
                                                <tr>
                                                    <td colspan="4" class="text-center py-4 text-muted">
                                                        <i class="bi bi-inbox fs-3 d-block mb-2"></i>
                                                        No forwarded submissions to review. All clear!
                                                    </td>
                                                </tr>
                                            </c:otherwise>
                                        </c:choose>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-4">
                        <div class="card p-4">
                            <h5 class="fw-bold mb-3">Department Breakdown</h5>
                            <ul class="list-group list-group-flush">
                                <c:forEach var="dept" items="${departmentBreakdown}">
                                    <li class="list-group-item d-flex justify-content-between align-items-center px-0 bg-transparent">
                                        <span class="text-dark">${dept.key}</span>
                                        <span class="badge bg-primary rounded-pill">${dept.value}</span>
                                    </li>
                                </c:forEach>
                                <c:if test="${empty departmentBreakdown}">
                                    <li class="list-group-item text-center text-muted px-0 bg-transparent">No department data found.</li>
                                </c:if>
                            </ul>
                        </div>
                    </div>
                </div>
            </c:when>

            <%-- ===== STUDENT DASHBOARD ===== --%>
            <c:otherwise>


            <!-- 4 Metrics Cards -->
            <div class="row row-cols-1 row-cols-md-2 row-cols-xl-4 g-4 mb-4">

                <!-- Total Activity Points -->
                <div class="col">
                    <div class="card h-100 p-3">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h6 class="text-muted fw-semibold mb-0">Activity Points</h6>
                            <div class="bg-warning bg-opacity-10 p-2 rounded text-warning">
                                <i class="bi bi-star-fill"></i>
                            </div>
                        </div>
                        <h3 class="fw-bold mb-1">${totalActivityPoints != null ? totalActivityPoints : 0}</h3>
                        <div class="small text-muted d-flex align-items-center">
                            <span>Total points earned</span>
                        </div>
                    </div>
                </div>

                <!-- Approved -->
                <div class="col">
                    <div class="card h-100 p-3">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h6 class="text-muted fw-semibold mb-0">Approved Achievements</h6>
                            <div class="bg-success bg-opacity-10 p-2 rounded text-success">
                                <i class="bi bi-check-circle"></i>
                            </div>
                        </div>
                        <h3 class="fw-bold mb-1">${approvedCount != null ? approvedCount : 0}</h3>
                        <div class="small text-muted d-flex align-items-center">
                            <span>Fully verified and approved</span>
                        </div>
                    </div>
                </div>

                <!-- Pending -->
                <div class="col">
                    <div class="card h-100 p-3">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h6 class="text-muted fw-semibold mb-0">Pending Review</h6>
                            <div class="bg-info bg-opacity-10 p-2 rounded text-info">
                                <i class="bi bi-clock"></i>
                            </div>
                        </div>
                        <h3 class="fw-bold mb-1">${pendingCount != null ? pendingCount : 0}</h3>
                        <div class="small text-muted d-flex align-items-center">
                            <span>Awaiting teacher review</span>
                        </div>
                    </div>
                </div>

                <!-- Total -->
                <div class="col">
                    <div class="card h-100 p-3">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h6 class="text-muted fw-semibold mb-0">Total Submissions</h6>
                            <div class="bg-primary bg-opacity-10 p-2 rounded text-primary">
                                <i class="bi bi-trophy"></i>
                            </div>
                        </div>
                        <h3 class="fw-bold mb-1">${totalAchievements != null ? totalAchievements : 0}</h3>
                        <div class="small d-flex align-items-center
                            ${monthChange != null && monthChange >= 0 ? 'text-success' : 'text-danger'}">
                            <i class="bi ${monthChange != null && monthChange >= 0 ? 'bi-arrow-up-short' : 'bi-arrow-down-short'} me-1"></i>
                            <span class="fw-semibold">${monthChange != null ? (monthChange >= 0 ? '+' : '') : '+'}${monthChange != null ? monthChange : 0}</span>
                            <span class="text-muted ms-1">from last month</span>
                        </div>
                    </div>
                </div>
            </div> <!-- end cards row -->

            <!-- Charts Row -->
            <div class="row g-4 mb-4">
                <!-- Monthly Achievements Bar Chart -->
                <div class="col-lg-8">
                    <div class="card h-100 p-4">
                        <div class="d-flex justify-content-between align-items-center mb-4">
                            <h5 class="fw-bold mb-0">Monthly Achievements</h5>
                            <span class="badge bg-light text-dark border">${java.time.Year.now()}</span>
                        </div>
                        <div style="height: 300px;">
                            <canvas id="monthlyChart"></canvas>
                        </div>
                    </div>
                </div>

                <!-- Category Distribution Donut Chart -->
                <div class="col-lg-4">
                    <div class="card h-100 p-4">
                        <div class="d-flex justify-content-between align-items-center mb-4">
                            <h5 class="fw-bold mb-0">Categories</h5>
                            <div class="text-muted small"><i class="bi bi-three-dots-vertical"></i></div>
                        </div>
                        <div style="height: 300px;" class="position-relative">
                            <canvas id="categoryChart"></canvas>
                            <div class="position-absolute top-50 start-50 translate-middle text-center">
                                <h4 class="fw-bold mb-0">${totalAchievements != null ? totalAchievements : 0}</h4>
                                <span class="small text-muted">Total</span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Widgets Row -->
            <div class="row g-4">
                <!-- Recent Achievements Table -->
                <div class="col-lg-8">
                    <div class="card p-4">
                        <div class="d-flex justify-content-between align-items-center mb-4">
                            <h5 class="fw-bold mb-0">Recent Achievements</h5>
                            <a href="${pageContext.request.contextPath}/achievements"
                                class="btn btn-sm btn-link text-decoration-none" style="color: var(--jm-dark-blue);">See
                                all</a>
                        </div>
                        <div class="table-responsive">
                            <table class="table table-hover align-middle mb-0">
                                <thead class="table-light text-muted small">
                                    <tr>
                                        <th style="width: 40%;">Name / Title</th>
                                        <th>Category</th>
                                        <th>Certificate</th>
                                        <th>Date</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:choose>
                                        <c:when test="${not empty recentAchievements}">
                                            <c:forEach var="achievement" items="${recentAchievements}">
                                                <tr>
                                                    <td>
                                                        <div class="d-flex align-items-center">
                                                            <div class="avatar bg-primary text-white rounded-circle d-flex align-items-center justify-content-center me-3 flex-shrink-0"
                                                                style="width: 36px; height: 36px;">
                                                                A
                                                            </div>
                                                            <div>
                                                                <h6 class="mb-0 fw-semibold"><c:out value="${achievement.title}" /></h6>
                                                            </div>
                                                        </div>
                                                    </td>
                                                    <td><span
                                                            class="badge bg-light text-dark border"><c:out value="${achievement.category != null ? achievement.category.name : 'Uncategorized'}" /></span>
                                                    </td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${not empty achievement.fileName}">
                                                                <a href="${pageContext.request.contextPath}/files/certificate?id=${achievement.id}"
                                                                   class="btn btn-sm btn-outline-success py-0 px-2" title="Download">
                                                                    <i class="bi bi-download"></i>
                                                                </a>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="text-muted small">&#8212;</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td class="text-muted small">${achievement.formattedDate}</td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${achievement.status == 'approved' || achievement.status == 'verified'}">
                                                                <div class="d-flex flex-column align-items-start gap-1">
                                                                    <span class="badge bg-success bg-opacity-10 text-success rounded-pill px-3">Approved</span>
                                                                    <c:if test="${achievement.activityPoints > 0}">
                                                                        <span class="small fw-bold text-success"><i class="bi bi-star-fill text-warning me-1"></i>+${achievement.activityPoints} pts</span>
                                                                    </c:if>
                                                                </div>
                                                            </c:when>
                                                            <c:when test="${achievement.status == 'forwarded'}">
                                                                <span class="badge bg-info bg-opacity-10 text-info rounded-pill px-3">Forwarded</span>
                                                            </c:when>
                                                            <c:when test="${achievement.status == 'rejected'}">
                                                                <span class="badge bg-danger bg-opacity-10 text-danger rounded-pill px-3">Rejected</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge bg-warning bg-opacity-10 text-warning rounded-pill px-3">Pending</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </c:when>
                                        <c:otherwise>
                                            <tr>
                                                <td colspan="5" class="text-center py-4 text-muted">No recent
                                                    achievements found. <a href="${pageContext.request.contextPath}/achievements?action=add">Add one now!</a></td>
                                            </tr>
                                        </c:otherwise>
                                    </c:choose>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>

                <!-- Profile Widget Sidebar -->
                <div class="col-lg-4">
                    <!-- Highlights Widget -->
                    <div class="card p-4">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h5 class="fw-bold mb-0">Highlights</h5>
                            <a href="${pageContext.request.contextPath}/achievements?action=add" class="btn btn-sm btn-outline-primary py-0 px-2">+</a>
                        </div>

                        <c:choose>
                            <c:when test="${not empty highlightAchievements}">
                                <c:forEach var="highlight" items="${highlightAchievements}" end="1">
                                    <div class="border rounded p-3 bg-light highlight-item mb-2">
                                        <div class="d-flex justify-content-between align-items-start mb-2">
                                            <span class="badge bg-primary"><c:out value="${highlight.category != null ? highlight.category.name : 'Achievement'}" /></span>
                                            <c:if test="${not empty highlight.fileName}">
                                                <i class="bi bi-file-earmark-check text-success" title="Certificate uploaded"></i>
                                            </c:if>
                                        </div>
                                        <h6 class="fw-bold mb-1"><c:out value="${highlight.title}" /></h6>
                                        <p class="small text-muted mb-0 text-truncate"><c:out value="${highlight.description}" /></p>
                                    </div>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <div class="text-center py-3 text-muted small">
                                    <i class="bi bi-star fs-3 d-block mb-2 text-light"></i>
                                    No highlights yet. Add an achievement to get started!
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div> <!-- end widgets row -->

            </c:otherwise>
        </c:choose>

        </main>

        <!-- Chart.js Setup with REAL DATA (only for student dashboard) -->
        <c:if test="${userRole != 'teacher' and userRole != 'academic_admin'}">
        <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
        <script>
            document.addEventListener("DOMContentLoaded", function () {
                // AchieveVault palette
                const cbPrimary = '#4F46E5';
                const cbPrimaryHover = '#4338CA';
                const cbInfo = '#0891B2';

                // Monthly Bar Chart (Real data from servlet)
                const ctxBar = document.getElementById('monthlyChart').getContext('2d');
                new Chart(ctxBar, {
                    type: 'bar',
                    data: {
                        labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
                        datasets: [
                            {
                                label: 'Academic',
                                data: ${monthlyAcademic != null ? monthlyAcademic : '[0,0,0,0,0,0,0,0,0,0,0,0]'},
                                backgroundColor: cbPrimary,
                                borderRadius: 6
                            },
                            {
                                label: 'Extracurricular',
                                data: ${monthlyExtracurricular != null ? monthlyExtracurricular : '[0,0,0,0,0,0,0,0,0,0,0,0]'},
                                backgroundColor: cbInfo,
                                borderRadius: 6
                            }
                        ]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        scales: {
                            y: { beginAtZero: true, grid: { borderDash: [2, 4] }, ticks: { stepSize: 1 } },
                            x: { grid: { display: false } }
                        },
                        plugins: {
                            legend: { position: 'top', align: 'end', labels: { usePointStyle: true, boxWidth: 8 } }
                        }
                    }
                });

                // Category Donut Chart (Real data from servlet)
                const catLabels = ${categoryLabels != null ? categoryLabels : "['No data']"};
                const catData = ${categoryData != null ? categoryData : '[0]'};

                const categoryColors = [cbPrimary, cbPrimaryHover, '#0891B2', '#059669', '#D97706', '#DC2626', '#7C3AED', '#EA580C', '#0D9488', '#DB2777', '#2563EB', '#7C3AED', '#E11D48'];

                const ctxDonut = document.getElementById('categoryChart').getContext('2d');
                new Chart(ctxDonut, {
                    type: 'doughnut',
                    data: {
                        labels: catLabels,
                        datasets: [{
                            data: catData,
                            backgroundColor: categoryColors.slice(0, catLabels.length),
                            borderWidth: 0,
                            hoverOffset: 4
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        cutout: '75%',
                        plugins: {
                            legend: { position: 'bottom', labels: { usePointStyle: true, boxWidth: 6, padding: 15 } }
                        }
                    }
                });
            });
        </script>
        </c:if>

        <jsp:include page="includes/footer.jsp" />