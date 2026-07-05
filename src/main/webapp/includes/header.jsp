<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%
    // Prevent browser from caching authenticated pages
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    // If session is invalid, redirect to login
    if (session == null || session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/LoginServlet");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AchieveVault - Achievement Tracker</title>
    
    <!-- Favicon -->
    <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/favicon.svg">
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css" rel="stylesheet">
    
    <!-- Flatpickr CSS for Date Formatting -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
    
    <!-- Custom CSS (includes Inter font import) -->
    <link href="${pageContext.request.contextPath}/css/style.css?v=2.0" rel="stylesheet">
</head>
<body>
    <!-- Top Navigation -->
    <nav class="navbar navbar-expand-lg navbar-light sticky-top" style="z-index: 1030;">
        <div class="container-fluid px-4">
            <!-- Brand -->
            <a class="navbar-brand" href="${pageContext.request.contextPath}/dashboard">
                <i class="bi bi-shield-check"></i>AchieveVault
            </a>
            
            <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#topNavBar" aria-controls="topNavBar" aria-expanded="false" aria-label="Toggle navigation">
                <span class="navbar-toggler-icon"></span>
            </button>
            
            <div class="collapse navbar-collapse" id="topNavBar">
                <!-- Search -->
                <form class="d-flex ms-auto my-2 my-lg-0 me-3">
                    <div class="input-group" style="width: 260px; border: 1px solid var(--cb-border); border-radius: var(--cb-radius-sm);">
                        <span class="input-group-text bg-transparent border-0 text-muted"><i class="bi bi-search"></i></span>
                        <input class="form-control border-0 bg-transparent text-dark" type="search" placeholder="Search achievements..." aria-label="Search" style="font-size:0.85rem; box-shadow: none;">
                    </div>
                </form>
                
                <!-- Right Aligned Items -->
                <ul class="navbar-nav mb-2 mb-lg-0 align-items-center">

                    
                    <!-- User Profile Dropdown -->
                    <li class="nav-item dropdown">
                        <a class="nav-link dropdown-toggle d-flex align-items-center gap-2" href="#" id="navbarDropdownMenuLink" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                            <c:choose>
                                <c:when test="${not empty sessionScope.user.avatar}">
                                    <img src="${pageContext.request.contextPath}/avatar/${sessionScope.user.avatar}"
                                         alt="Avatar" class="rounded-circle"
                                         style="width:32px;height:32px;object-fit:cover;border:2px solid var(--cb-primary);">
                                </c:when>
                                <c:otherwise>
                                    <div class="bg-light rounded-circle d-flex align-items-center justify-content-center border" style="width:32px;height:32px;">
                                        <i class="bi bi-person-fill text-muted"></i>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                            <span class="d-none d-md-block fw-semibold" style="font-size:0.85rem;">Profile</span>
                        </a>
                        <ul class="dropdown-menu dropdown-menu-end" aria-labelledby="navbarDropdownMenuLink">
                            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/profile?v=2"><i class="bi bi-person me-2"></i> My Account</a></li>
                            <li><hr class="dropdown-divider"></li>
                            <li><a class="dropdown-item text-danger" href="${pageContext.request.contextPath}/logout"><i class="bi bi-box-arrow-right me-2"></i> Logout</a></li>
                        </ul>
                    </li>
                </ul>
            </div>
        </div>
    </nav>
    <div class="container-fluid p-0">
        <div class="row g-0">
