<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
    <!-- Sidebar Navigation -->
    <div class="col-md-3 col-lg-2 d-md-block collapse position-relative" id="sidebarMenu">
        <div class="position-sticky pt-3" style="top: 56px; height: calc(100vh - 56px); overflow-y: auto; display: flex; flex-direction: column;">
            <ul class="nav flex-column mb-auto">
                <c:if test="${sessionScope.user.role != 'super_admin'}">
                    <li class="sidebar-section-title">Main</li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/dashboard">
                            <i class="bi bi-grid-1x2"></i>
                            Dashboard
                        </a>
                    </li>
                    <c:if test="${sessionScope.user.role != 'teacher' and sessionScope.user.role != 'academic_admin'}">
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/achievements">
                            <i class="bi bi-trophy"></i>
                            Achievements
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/categories">
                            <i class="bi bi-collection"></i>
                            Categories
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/goals">
                            <i class="bi bi-bullseye"></i>
                            Goals
                        </a>
                    </li>

                    <li class="sidebar-section-title">Insight</li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/analytics">
                            <i class="bi bi-bar-chart-line"></i>
                            Analytics
                        </a>
                    </li>
                    </c:if>
                </c:if>

                <c:if test="${not empty sessionScope.user and (sessionScope.user.role == 'teacher' or sessionScope.user.role == 'academic_admin')}">
                    <li class="sidebar-section-title text-warning mt-3">Administration</li>
                    <li class="nav-item">
                        <a class="nav-link text-warning" href="${pageContext.request.contextPath}/admin/achievements">
                            <i class="bi bi-shield-lock"></i>
                            Admin Panel
                        </a>
                    </li>
                    <c:if test="${sessionScope.user.role == 'academic_admin'}">
                        <li class="nav-item">
                            <a class="nav-link text-warning" href="${pageContext.request.contextPath}/admin/groups">
                                <i class="bi bi-collection"></i>
                                Student Groups
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link text-warning" href="${pageContext.request.contextPath}/admin/teachers">
                                <i class="bi bi-person-workspace"></i>
                                Teachers
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link text-warning" href="${pageContext.request.contextPath}/admin/students">
                                <i class="bi bi-people"></i>
                                Students
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link text-warning" href="${pageContext.request.contextPath}/admin/bulk-import">
                                <i class="bi bi-file-earmark-spreadsheet"></i>
                                Bulk Import
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link text-warning" href="${pageContext.request.contextPath}/admin/point-rules">
                                <i class="bi bi-stars"></i>
                                Point Rules
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link text-warning" href="${pageContext.request.contextPath}/admin/courses">
                                <i class="bi bi-journal-bookmark"></i>
                                Courses
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link text-warning" href="${pageContext.request.contextPath}/admin/departments">
                                <i class="bi bi-building"></i>
                                Departments
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link text-warning" href="${pageContext.request.contextPath}/admin/categories">
                                <i class="bi bi-tags"></i>
                                Categories
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link text-warning" href="${pageContext.request.contextPath}/admin/audit-log">
                                <i class="bi bi-journal-check"></i>
                                Audit Log
                            </a>
                        </li>
                    </c:if>
                    <c:if test="${sessionScope.user.role == 'teacher'}">
                        <li class="nav-item">
                            <a class="nav-link text-warning" href="${pageContext.request.contextPath}/teacher/groups">
                                <i class="bi bi-collection"></i>
                                Student Groups
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link text-warning" href="${pageContext.request.contextPath}/teacher/students">
                                <i class="bi bi-people"></i>
                                My Students
                            </a>
                        </li>
                    </c:if>
                </c:if>

                <c:if test="${not empty sessionScope.user and sessionScope.user.role == 'super_admin'}">
                    <li class="sidebar-section-title mt-3" style="color: #7c3aed;">Super Admin</li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/superadmin/dashboard" style="color: #7c3aed;">
                            <i class="bi bi-speedometer2"></i>
                            Dashboard
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/superadmin/users" style="color: #7c3aed;">
                            <i class="bi bi-person-gear"></i>
                            User Management
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/superadmin/institutions" style="color: #7c3aed;">
                            <i class="bi bi-building"></i>
                            Institutions
                        </a>
                    </li>


                </c:if>

            </ul>


        </div>
    </div>