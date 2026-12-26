<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<jsp:include page="includes/header.jsp" />
<jsp:include page="includes/sidebar.jsp" />

<main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content pb-5">

  <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
    <div>
      <nav aria-label="breadcrumb">
        <ol class="breadcrumb mb-1 small text-muted">
          <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/dashboard" class="text-decoration-none">Dashboard</a></li>
          <li class="breadcrumb-item active" aria-current="page">Point Rules</li>
        </ol>
      </nav>
      <h1 class="h2 fw-bold" style="color: var(--cb-dark);">
        <i class="bi bi-stars me-2 text-warning"></i>Activity Point Configuration
      </h1>
      <p class="text-muted mb-0">Set point values for each certificate category. Points are automatically assigned when an achievement is approved.</p>
    </div>
  </div>

  <c:if test="${not empty error}">
    <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-exclamation-triangle-fill me-2"></i>${fn:escapeXml(error)}
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  </c:if>

  <c:if test="${param.success == 'saved'}">
    <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-check-circle-fill me-2"></i>Point rules saved successfully!
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  </c:if>

  <c:if test="${param.error == 'unauthorized'}">
    <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-shield-exclamation me-2"></i>You are not authorized to modify rules for that group.
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  </c:if>

  <c:choose>
    <c:when test="${empty groups}">
      <div class="alert alert-warning border-0 shadow-sm" role="alert">
        <i class="bi bi-exclamation-triangle-fill me-2"></i>No active student groups found. <a href="${pageContext.request.contextPath}/admin/groups" class="alert-link">Create a group first</a>.
      </div>
    </c:when>
    <c:otherwise>

      <!-- Group Selector -->
      <div class="card border-0 shadow-sm mb-4" style="border-radius: var(--cb-radius);">
        <div class="card-body py-3 px-4">
          <div class="row align-items-center">
            <div class="col-auto">
              <label for="groupSelector" class="form-label fw-semibold mb-0" style="color: var(--cb-dark);">
                <i class="bi bi-collection me-1 text-warning"></i>Student Group
              </label>
            </div>
            <div class="col-md-4">
              <select class="form-select" id="groupSelector"
                      onchange="window.location.href='${pageContext.request.contextPath}/admin/point-rules?groupId=' + this.value;">
                <c:forEach var="g" items="${groups}">
                  <option value="${g.id}" ${g.id == selectedGroupId ? 'selected' : ''}>
                    ${fn:escapeXml(g.groupName)}
                  </option>
                </c:forEach>
              </select>
            </div>
            <c:if test="${not empty selectedGroup}">
              <div class="col-auto ms-auto">
                <span class="badge bg-primary bg-opacity-10 text-primary fw-semibold px-3 py-2">
                  <i class="bi bi-people-fill me-1"></i>${selectedGroup.studentCount} Students
                </span>
                <c:if test="${not empty selectedGroup.department}">
                  <span class="badge bg-info bg-opacity-10 text-info fw-semibold px-3 py-2 ms-1">
                    <i class="bi bi-diagram-3 me-1"></i>${fn:escapeXml(selectedGroup.departmentName)}
                  </span>
                </c:if>
              </div>
            </c:if>
          </div>
        </div>
      </div>

      <!-- Point Rules Table for Selected Group -->
      <c:if test="${not empty selectedGroupId}">
        <div class="card border-0 shadow-sm" style="border-radius: var(--cb-radius);">
          <div class="card-body p-0">
            <form action="${pageContext.request.contextPath}/admin/point-rules" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
              <input type="hidden" name="groupId" value="${selectedGroupId}">
              <div class="table-responsive">
                <table class="table table-hover align-middle mb-0" style="font-size: 0.95rem;">
                  <thead class="table-light">
                    <tr>
                      <th class="py-3 px-4 fw-semibold text-muted" style="min-width: 250px;">Category</th>
                      <th class="py-3 px-4 fw-semibold text-muted">Type</th>
                      <th class="py-3 px-4 fw-semibold text-center text-primary" style="min-width: 110px;">Standard</th>
                      <th class="py-3 px-2 fw-semibold text-center text-warning" style="min-width: 100px;">1st Prize</th>
                      <th class="py-3 px-2 fw-semibold text-center text-secondary" style="min-width: 100px;">2nd Prize</th>
                      <th class="py-3 px-4 fw-semibold text-center text-danger" style="min-width: 100px;">3rd Prize</th>
                    </tr>
                  </thead>
                  <tbody>
                    <c:forEach var="cat" items="${categories}">
                      <tr>
                        <td class="px-4 py-3">
                          <div class="d-flex align-items-center gap-2">
                            <i class="bi ${fn:escapeXml(cat.icon)} text-warning" style="font-size: 1.1rem;"></i>
                            <span class="fw-semibold text-dark">${fn:escapeXml(cat.name)}</span>
                          </div>
                        </td>
                        <td class="px-4 py-3">
                          <span class="badge bg-light text-muted border text-capitalize">${cat.type}</span>
                        </td>
                        <td class="px-4 py-3 text-center">
                          <c:set var="ruleObj" value="${ruleMap[cat.id]}" />
                          <c:set var="stdVal" value="${not empty ruleObj ? ruleObj.pointValue : '0'}" />
                          <input type="number"
                                 name="points_${cat.id}"
                                 class="form-control form-control-sm text-center mx-auto border-primary border-opacity-25"
                                 style="width: 80px; ${empty stdVal || stdVal == '0' ? 'background: #f8f9fa; color: #adb5bd;' : ''}"
                                 value="${stdVal}" min="0" max="1000"
                                 placeholder="0"
                                 onfocus="this.style.background='#fff'; this.style.color='#212529';"
                                 onblur="if(this.value=='0' || this.value==''){this.style.background='#f8f9fa'; this.style.color='#adb5bd';}">
                        </td>
                        <td class="px-2 py-3 text-center">
                          <c:set var="fpVal" value="${not empty ruleObj ? ruleObj.firstPrizePoints : ''}" />
                          <input type="number" name="points_first_${cat.id}"
                                 class="form-control form-control-sm text-center mx-auto" style="width: 70px;"
                                 value="${fpVal}" min="0" max="1000" placeholder="-" title="Fallback to Standard if empty">
                        </td>
                        <td class="px-2 py-3 text-center">
                          <c:set var="spVal" value="${not empty ruleObj ? ruleObj.secondPrizePoints : ''}" />
                          <input type="number" name="points_second_${cat.id}"
                                 class="form-control form-control-sm text-center mx-auto" style="width: 70px;"
                                 value="${spVal}" min="0" max="1000" placeholder="-" title="Fallback to Standard if empty">
                        </td>
                        <td class="px-4 py-3 text-center">
                          <c:set var="tpVal" value="${not empty ruleObj ? ruleObj.thirdPrizePoints : ''}" />
                          <input type="number" name="points_third_${cat.id}"
                                 class="form-control form-control-sm text-center mx-auto" style="width: 70px;"
                                 value="${tpVal}" min="0" max="1000" placeholder="-" title="Fallback to Standard if empty">
                        </td>
                      </tr>
                    </c:forEach>
                  </tbody>
                </table>
              </div>
              <div class="p-3 border-top d-flex justify-content-between align-items-center">
                <span class="small text-muted"><i class="bi bi-info-circle me-1"></i>Prize points fallback to the Standard point value if left empty.</span>
                <button type="submit" class="btn btn-primary px-4">
                  <i class="bi bi-save me-1"></i> Save Rules
                </button>
              </div>
            </form>
          </div>
        </div>
      </c:if>

    </c:otherwise>
  </c:choose>

</main>
<jsp:include page="includes/footer.jsp" />
