<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<jsp:include page="includes/header.jsp" />
<jsp:include page="includes/sidebar.jsp" />

<link href="https://cdn.jsdelivr.net/npm/choices.js@10.2.0/public/assets/styles/choices.min.css" rel="stylesheet">

<main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content pb-5">

  <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
    <div>
      <nav aria-label="breadcrumb">
        <ol class="breadcrumb mb-1 small text-muted">
          <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/superadmin/dashboard" class="text-decoration-none">Super Admin</a></li>
          <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/superadmin/users" class="text-decoration-none">Users</a></li>
          <li class="breadcrumb-item active" aria-current="page">Create User</li>
        </ol>
      </nav>
      <h1 class="h2 fw-bold" style="color: var(--cb-dark);">
        <i class="bi bi-person-plus me-2" style="color: #7c3aed;"></i>
        Create
        <c:choose>
          <c:when test="${createRole == 'academic_admin'}">Academic Admin</c:when>
          <c:when test="${createRole == 'user'}">Student</c:when>
          <c:otherwise>Teacher</c:otherwise>
        </c:choose>
        Account
      </h1>
    </div>
  </div>

  <c:if test="${not empty error}">
    <div class="alert alert-danger border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
      <i class="bi bi-exclamation-triangle-fill"></i>
      <div>${fn:escapeXml(error)}</div>
    </div>
  </c:if>

  <div class="row justify-content-center">
    <div class="col-lg-7">
      <div class="card border-0 shadow-sm" style="border-radius: var(--cb-radius);">
        <div class="card-body p-4">
          <form action="${pageContext.request.contextPath}/superadmin/users" method="POST">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
            <input type="hidden" name="action" value="create">
            <input type="hidden" name="role" value="${createRole}">

            <div class="mb-3">
              <label for="name" class="form-label fw-semibold">Full Name <span class="text-danger">*</span></label>
              <input type="text" class="form-control" id="name" name="name" placeholder="e.g., Dr. Jane Smith" required>
            </div>

            <div class="mb-3">
              <label for="email" class="form-label fw-semibold">Email Address <span class="text-danger">*</span></label>
              <input type="email" class="form-control" id="email" name="email" placeholder="e.g., jane.smith@university.edu" required>
            </div>

            <div class="row mb-3">
              <div class="col-md-6">
                <label for="password" class="form-label fw-semibold">Password <span class="text-danger">*</span></label>
                <div class="password-field-wrapper" data-validate="true" data-min-length="6">
                  <div class="input-group">
                    <input type="password" class="form-control" id="password" name="password" required minlength="6">
                    <button type="button" class="password-toggle-btn input-group-text bg-white text-muted" data-target="password">
                      <i class="bi bi-eye"></i>
                    </button>
                  </div>
                </div>
              </div>
              <div class="col-md-6">
                <label for="confirm_password" class="form-label fw-semibold">Confirm Password <span class="text-danger">*</span></label>
                <div class="password-field-wrapper" data-validate="true" data-min-length="6" data-match-target="password">
                  <div class="input-group">
                    <input type="password" class="form-control" id="confirm_password" name="confirm_password" required minlength="6">
                    <button type="button" class="password-toggle-btn input-group-text bg-white text-muted" data-target="confirm_password">
                      <i class="bi bi-eye"></i>
                    </button>
                  </div>
                </div>
              </div>
            </div>

            <div class="mb-3">
              <label for="institution" class="form-label fw-semibold">Institution <span class="text-danger">*</span></label>
              <select name="institution" id="institution" class="form-select" required>
                <option value="" data-id="">-- Select Institution --</option>
                <c:forEach items="${institutionList}" var="inst">
                  <option value="${fn:escapeXml(inst.name)}" data-id="${inst.id}"
                    <c:if test="${inst.name == param.institution}">selected</c:if>
                  >${fn:escapeXml(inst.name)}</option>
                </c:forEach>
              </select>
            </div>

            <c:if test="${createRole == 'teacher' || createRole == 'user'}">
            <div class="mb-3" id="departmentGroup">
              <label for="department" class="form-label fw-semibold">Department <span class="text-danger">*</span></label>
              <select class="form-select" id="department" name="department" required>
                <option value="" disabled selected>Select institution first</option>
              </select>
              <div class="form-text">Departments are loaded based on the selected institution.</div>
            </div>
            </c:if>

            <c:if test="${createRole == 'user'}">
            <div class="row mb-3">
              <div class="col-md-6">
                <label for="admission_number" class="form-label fw-semibold">Admission Number</label>
                <input type="text" class="form-control" id="admission_number" name="admission_number" required>
              </div>
              <div class="col-md-6">
                <label for="register_number" class="form-label fw-semibold">Register Number</label>
                <input type="text" class="form-control" id="register_number" name="register_number" required>
              </div>
            </div>
            </c:if>

            <div class="mb-3">
              <label class="form-label fw-semibold">Role</label>
              <input type="text" class="form-control"
                     value="${createRole == 'academic_admin' ? 'Academic Admin' : (createRole == 'user' ? 'Student' : 'Teacher')}" disabled>
            </div>

            <div class="d-flex gap-2 mt-4">
              <button type="submit" class="btn btn-primary px-4">
                <i class="bi bi-person-plus me-1"></i> Create Account
              </button>
              <a href="${pageContext.request.contextPath}/superadmin/users" class="btn btn-outline-secondary px-4">Cancel</a>
            </div>
          </form>
        </div>
      </div>
    </div>
  </div>

</main>

<script src="https://cdn.jsdelivr.net/npm/choices.js@10.2.0/public/assets/scripts/choices.min.js"></script>
<script>
function generatePassword() {
  var chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghjkmnpqrstuvwxyz23456789!@#$';
  var password = '';
  for (var i = 0; i < 12; i++) {
    password += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  document.getElementById('password').value = password;
}

// Build institution name -> id map
var institutionMap = {};
(function() {
    var opts = document.getElementById('institution').options;
    for (var i = 0; i < opts.length; i++) {
        if (opts[i].value && opts[i].getAttribute('data-id')) {
            institutionMap[opts[i].value] = opts[i].getAttribute('data-id');
        }
    }
})();

var departmentChoices = null;

document.addEventListener('DOMContentLoaded', function() {
    // Initialize searchable institution dropdown
    var institutionChoices = new Choices('#institution', {
        searchEnabled: true,
        searchPlaceholderValue: 'Type to search institutions...',
        itemSelectText: '',
        shouldSort: true
    });

    // Initialize department dropdown only if it exists (teacher form only)
    var deptEl = document.getElementById('department');
    if (deptEl) {
        departmentChoices = new Choices('#department', {
            searchEnabled: true,
            searchPlaceholderValue: 'Type to search departments...',
            itemSelectText: '',
            shouldSort: true
        });
    }

    // Listen for institution selection change
    var instContainer = institutionChoices.containerOuter.element;
    instContainer.addEventListener('choice', function(e) {
        var selectedName = e.detail.choice.value;
        var institutionId = institutionMap[selectedName] || '';
        if (departmentChoices) {
            loadDepartments(institutionId);
        }
    });

    // Fallback: native change event
    document.getElementById('institution').addEventListener('change', function(e) {
        var selectedName = e.target.value;
        var institutionId = institutionMap[selectedName] || '';
        if (departmentChoices) {
            loadDepartments(institutionId);
        }
    });
});

function loadDepartments(institutionId) {
    departmentChoices.clearStore();

    if (!institutionId || institutionId === '') {
        departmentChoices.setChoices(
            [{ value: '', label: 'Select institution first', disabled: true, selected: true }],
            'value', 'label', true
        );
        return;
    }

    departmentChoices.setChoices(
        [{ value: '', label: 'Loading departments...', disabled: true, selected: true }],
        'value', 'label', true
    );

    var contextPath = '${pageContext.request.contextPath}';
    fetch(contextPath + '/api/departments?institutionId=' + encodeURIComponent(institutionId))
        .then(function(response) { return response.json(); })
        .then(function(departments) {
            var choices = [];
            if (departments.length === 0) {
                choices.push({ value: '', label: 'No departments available', disabled: true, selected: true });
            } else {
                choices.push({ value: '', label: 'Select department', disabled: true, selected: true });
                departments.forEach(function(dept) {
                    choices.push({ value: dept.name, label: dept.name });
                });
            }
            departmentChoices.setChoices(choices, 'value', 'label', true);
        })
        .catch(function(err) {
            console.error('Error loading departments:', err);
            departmentChoices.setChoices(
                [{ value: '', label: 'Error loading departments', disabled: true, selected: true }],
                'value', 'label', true
            );
        });
}
</script>

<script src="${pageContext.request.contextPath}/js/password-utils.js"></script>
<jsp:include page="includes/footer.jsp" />
