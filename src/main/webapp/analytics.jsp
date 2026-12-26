<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
        <jsp:include page="includes/header.jsp" />
        <jsp:include page="includes/sidebar.jsp" />
        <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

        <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content pb-5">

            <div
                class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
                <h1 class="h2 fw-bold" style="color: var(--jm-dark-blue);">Analytics & Reports</h1>
            </div>

            <!-- Top Stats Row -->
            <div class="row g-3 mb-4">
                <div class="col-md-3">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-body">
                            <h6 class="text-muted small fw-bold text-uppercase mb-2">Total Logged</h6>
                            <h3 class="fw-bold mb-0">${totalAchievements}</h3>
                            <div class="text-muted small mt-1">All-time achievements</div>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-body">
                            <h6 class="text-muted small fw-bold text-uppercase mb-2">Verified Status</h6>
                            <h3 class="fw-bold mb-0 text-success">${verifiedCount}</h3>
                            <div class="text-muted small mt-1">${pendingCount} Pending Verification</div>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-body">
                            <h6 class="text-muted small fw-bold text-uppercase mb-2">Academic Profile</h6>
                            <h3 class="fw-bold mb-0" style="color: var(--jm-blue);">${academicCount}</h3>
                            <div class="text-muted small mt-1">Core curriculum wins</div>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-body">
                            <h6 class="text-muted small fw-bold text-uppercase mb-2">Extracurricular</h6>
                            <h3 class="fw-bold mb-0" style="color: var(--jm-orange, #F97316);">${extracurricularCount}</h3>
                            <div class="text-muted small mt-1">Outside the classroom</div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Charts Row 1 -->
            <div class="row g-4 mb-4">
                <div class="col-lg-8">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-header bg-white border-0 pt-4 pb-0">
                            <h5 class="fw-bold mb-0">Achievement Trends (Monthly)</h5>
                        </div>
                        <div class="card-body">
                            <canvas id="trendChart" height="100"></canvas>
                        </div>
                    </div>
                </div>
                <div class="col-lg-4">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-header bg-white border-0 pt-4 pb-0">
                            <h5 class="fw-bold mb-0">Type Distribution</h5>
                        </div>
                        <div class="card-body d-flex align-items-center justify-content-center">
                            <canvas id="typeChart" height="250"></canvas>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Charts Row 2 -->
            <div class="row g-4 mb-4">
                <div class="col-lg-5">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-header bg-white border-0 pt-4 pb-0">
                            <h5 class="fw-bold mb-0">Category Breakdown</h5>
                        </div>
                        <div class="card-body">
                            <canvas id="categoryChart" height="200"></canvas>
                        </div>
                    </div>
                </div>
                <div class="col-lg-7">
                    <div class="card border-0 shadow-sm h-100">
                        <div
                            class="card-header bg-white border-0 pt-4 pb-0 d-flex justify-content-between align-items-center">
                            <h5 class="fw-bold mb-0">Top Highlighted Achievements</h5>
                            <a href="achievements" class="btn btn-sm btn-link text-decoration-none">View All</a>
                        </div>
                        <div class="card-body p-0">
                            <div class="list-group list-group-flush mt-2">
                                <c:choose>
                                    <c:when test="${not empty topAchievements}">
                                        <c:forEach var="a" items="${topAchievements}">
                                            <div class="list-group-item px-4 py-3 border-0 border-bottom">
                                                <div
                                                    class="d-flex w-100 justify-content-between align-items-center mb-1">
                                                    <div class="d-flex align-items-center">
                                                        <h6 class="mb-0 fw-bold d-flex align-items-center gap-2">
                                                            ${fn:escapeXml(a.title)}
                                                            <c:if test="${not empty a.prizeRank}">
                                                                <span class="badge bg-warning text-dark border border-warning" style="font-size: 0.7em;">
                                                                    <i class="bi bi-award-fill me-1"></i>${fn:escapeXml(a.prizeRank)}
                                                                </span>
                                                            </c:if>
                                                        </h6>
                                                        <c:if test="${not empty a.fileName}">
                                                            <a href="files/certificate?id=${a.id}"
                                                               class="ms-2 text-success" title="Download certificate">
                                                                <i class="bi bi-download"></i>
                                                            </a>
                                                        </c:if>
                                                    </div>
                                                    <small class="text-muted">${a.formattedDate}</small>
                                                </div>
                                                <p class="mb-1 small text-muted text-truncate" style="max-width: 90%;">
                                                    ${fn:escapeXml(a.description)}</p>
                                                <span class="badge bg-light text-dark border"><i
                                                        class="bi ${fn:escapeXml(a.category != null ? a.category.icon : 'bi-tag')} me-1"></i>
                                                    ${fn:escapeXml(a.category != null ? a.category.name : 'Uncategorized')}</span>
                                            </div>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="p-4 text-center text-muted small">No highlighted achievements yet.
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

        </main>

        <script>
            document.addEventListener("DOMContentLoaded", function () {
                // AchieveVault palette
                const cbPrimary = '#4F46E5';
                const cbPrimaryHover = '#4338CA';
                const cbLight = '#EEF2FF';
                const cbInfo = '#0891B2';

                // 1. Trend Line Chart (Real data from servlet)
                const trendCtx = document.getElementById('trendChart').getContext('2d');
                new Chart(trendCtx, {
                    type: 'line',
                    data: {
                        labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
                        datasets: [{
                            label: 'Achievements Logged',
                            data: ${monthlyTrend != null ? monthlyTrend : '[0,0,0,0,0,0,0,0,0,0,0,0]'},
                            borderColor: cbPrimary,
                            backgroundColor: 'rgba(79, 70, 229, 0.08)',
                            tension: 0.4,
                            fill: true,
                            pointBackgroundColor: cbPrimaryHover
                        }]
                    },
                    options: {
                        responsive: true,
                        plugins: { legend: { display: false } },
                        scales: {
                            y: { beginAtZero: true, grid: { borderDash: [2, 2] }, ticks: { stepSize: 1 } },
                            x: { grid: { display: false } }
                        }
                    }
                });

                // 2. Type Distribution Doughnut (Real data from servlet)
                const typeCtx = document.getElementById('typeChart').getContext('2d');
                new Chart(typeCtx, {
                    type: 'doughnut',
                    data: {
                        labels: ['Academic', 'Extracurricular', 'Professional'],
                        datasets: [{
                            data: [${academicCount}, ${extracurricularCount}, ${professionalCount}],
                            backgroundColor: [cbPrimary, '#D97706', '#059669'],
                            borderWidth: 0,
                            hoverOffset: 4
                        }]
                    },
                    options: {
                        responsive: true,
                        plugins: {
                            legend: { position: 'bottom', labels: { usePointStyle: true, padding: 20 } }
                        },
                        cutout: '70%'
                    }
                });

                // 3. Category Breakdown Bar Chart (Real data from servlet)
                const catLabels = ${catLabels != null ? catLabels : "['No data']"};
                const catData = ${catData != null ? catData : '[0]'};

                const categoryCtx = document.getElementById('categoryChart').getContext('2d');
                new Chart(categoryCtx, {
                    type: 'bar',
                    data: {
                        labels: catLabels,
                        datasets: [{
                            label: 'Achievements',
                            data: catData,
                            backgroundColor: cbPrimary,
                            borderRadius: 4
                        }]
                    },
                    options: {
                        indexAxis: 'y', // Horizontal bars
                        responsive: true,
                        plugins: { legend: { display: false } },
                        scales: {
                            x: { beginAtZero: true, grid: { display: false }, ticks: { stepSize: 1 } },
                            y: { grid: { borderDash: [2, 2] } }
                        }
                    }
                });
            });
        </script>

        <jsp:include page="includes/footer.jsp" />