<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
        <jsp:include page="includes/header.jsp" />
        <jsp:include page="includes/sidebar.jsp" />

        <!-- Cropper.js -->
        <link href="${pageContext.request.contextPath}/css/cropper.min.css" rel="stylesheet">
        <script src="${pageContext.request.contextPath}/js/cropper.min.js"></script>

        <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content pb-5">

            <div
                class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-4 border-bottom">
                <div>
                    <nav aria-label="breadcrumb">
                        <ol class="breadcrumb mb-1 small text-muted">
                            <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/dashboard"
                                    class="text-decoration-none">Dashboard</a></li>
                            <li class="breadcrumb-item active" aria-current="page">My Account</li>
                        </ol>
                    </nav>
                    <h1 class="h2 fw-bold" style="color: var(--cb-dark);">My Account</h1>
                </div>
            </div>

            <!-- Success / Error Alerts -->
            <c:if test="${param.success == '1'}">
                <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
                    <i class="bi bi-check-circle-fill fs-5"></i>
                    <div><strong>Profile updated!</strong> Your changes have been saved successfully.</div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>
            <c:if test="${param.error == '1'}">
                <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
                    <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                    <div><strong>Update failed.</strong> There was an issue saving your profile. Please try again.</div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>

            <!-- Password Change Alerts -->
            <c:if test="${param.pwd_success == '1'}">
                <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
                    <i class="bi bi-check-circle-fill fs-5"></i>
                    <div><strong>Password updated!</strong> Your password has been changed successfully.</div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>
            <c:if test="${param.pwd_error == 'mismatch'}">
                <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
                    <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                    <div><strong>Passwords don't match.</strong> The new password and confirmation must be identical.</div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>
            <c:if test="${param.pwd_error == 'invalid'}">
                <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
                    <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                    <div><strong>Incorrect password.</strong> The current password you entered is wrong.</div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>
            <c:if test="${param.pwd_error == 'short'}">
                <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
                    <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                    <div><strong>Password too short.</strong> New password must be at least 6 characters long.</div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>
            <c:if test="${param.pwd_error == 'failed'}">
                <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm d-flex align-items-center gap-2" role="alert" style="border-radius: var(--cb-radius);">
                    <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                    <div><strong>Password update failed.</strong> An unexpected error occurred. Please try again.</div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>

            <div class="row g-4">

                    <!-- Left Column: Profile Card -->
                    <div class="col-lg-4">
                        <div class="card border-0 shadow-sm p-4 text-center">
                            <!-- Avatar Upload Area -->
                            <div class="mx-auto mb-3 position-relative" style="width: 140px; height: 140px;">
                                <div class="avatar-upload-wrapper rounded-circle overflow-hidden position-relative"
                                     style="width: 140px; height: 140px; cursor: pointer; border: 3px solid var(--cb-primary-soft);"
                                     onclick="document.getElementById('avatarFileInput').click();">

                                    <!-- Current Avatar or Default -->
                                    <c:choose>
                                        <c:when test="${not empty profileUser.avatar}">
                                            <img id="avatarPreview"
                                                 src="${pageContext.request.contextPath}/avatar/${profileUser.avatar}"
                                                 alt="Profile Photo"
                                                 style="width: 100%; height: 100%; object-fit: cover;">
                                        </c:when>
                                        <c:otherwise>
                                            <div id="avatarPreview"
                                                 class="d-flex align-items-center justify-content-center bg-primary bg-opacity-10 w-100 h-100">
                                                <span class="fw-bold" style="font-size: 3rem; color: var(--cb-primary);">
                                                    ${fn:escapeXml(not empty profileUser.name ? profileUser.name.substring(0,1).toUpperCase() : 'U')}
                                                </span>
                                            </div>
                                        </c:otherwise>
                                    </c:choose>

                                    <!-- Hover Overlay -->
                                    <div class="avatar-overlay position-absolute top-0 start-0 w-100 h-100 d-flex flex-column align-items-center justify-content-center"
                                         style="background: rgba(0,0,0,0.5); opacity: 0; transition: opacity 0.25s ease;">
                                        <i class="bi bi-camera-fill text-white fs-3"></i>
                                        <span class="text-white small mt-1 fw-semibold">Change Photo</span>
                                    </div>
                                </div>
                            </div>
                            <!-- Hidden File Input for Avatar (Outside the main form so it doesn't submit normally) -->
                            <input type="file" id="avatarFileInput" accept=".jpg,.jpeg,.png,.gif,.webp" class="d-none">

                            <c:if test="${not empty profileUser.avatar}">
                                <div class="mt-2">
                                    <button type="button" class="btn btn-sm btn-outline-danger" onclick="removeAvatar()">
                                        <i class="bi bi-trash"></i> Remove Photo
                                    </button>
                                </div>
                            </c:if>

                            <h5 class="fw-bold mb-1" style="color: var(--cb-dark);">${fn:escapeXml(profileUser.name)}</h5>
                            <p class="text-muted small mb-3">${fn:escapeXml(profileUser.email)}</p>

                            <c:if test="${profileUser.role != 'super_admin'}">
                                <c:if test="${not empty profileUser.institution}">
                                    <div class="d-flex align-items-center justify-content-center gap-2 mb-1">
                                        <i class="bi bi-building text-muted small"></i>
                                        <span class="small text-muted">${fn:escapeXml(profileUser.institution)}</span>
                                    </div>
                                </c:if>
                                <c:if test="${not empty profileUser.department}">
                                    <div class="d-flex align-items-center justify-content-center gap-2 mb-3">
                                        <i class="bi bi-mortarboard text-muted small"></i>
                                        <span class="small text-muted">${fn:escapeXml(not empty profileUser.departmentName ? profileUser.departmentName : profileUser.department)}</span>
                                    </div>
                                </c:if>
                            </c:if>


                        </div>
                    </div>

                    <!-- Right Column: Edit Form -->
                    <div class="col-lg-8">
                        <div class="card border-0 shadow-sm p-4">
                            <h5 class="fw-bold mb-4 border-bottom pb-3" style="color: var(--cb-dark);">
                                <i class="bi bi-person-lines-fill me-2" style="color: var(--cb-primary);"></i>Personal Information
                            </h5>

                            <c:if test="${profileUser.role == 'super_admin'}">
                                <form action="${pageContext.request.contextPath}/profile" method="POST">
                                <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                            </c:if>
                            <div class="row g-3 mb-3">
                                <div class="col-md-6">
                                    <label for="name" class="form-label fw-semibold small text-dark">Full Name <span class="text-danger">*</span></label>
                                    <div class="input-group">
                                        <span class="input-group-text bg-white"><i class="bi bi-person text-muted"></i></span>
                                        <input type="text" class="form-control ${profileUser.role != 'super_admin' ? 'bg-light' : ''}" id="name" name="name"
                                               value="${fn:escapeXml(profileUser.name)}" ${profileUser.role != 'super_admin' ? 'disabled' : 'required'}>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <label for="email" class="form-label fw-semibold small text-dark">Email Address <span class="text-danger">*</span></label>
                                    <div class="input-group">
                                        <span class="input-group-text bg-white"><i class="bi bi-envelope text-muted"></i></span>
                                        <input type="email" class="form-control ${profileUser.role != 'super_admin' ? 'bg-light' : ''}" id="email" name="email"
                                               value="${fn:escapeXml(profileUser.email)}" ${profileUser.role != 'super_admin' ? 'disabled' : 'required'}>
                                    </div>
                                </div>
                            </div>
                            <c:if test="${profileUser.role == 'super_admin'}">
                                <div class="d-flex justify-content-end mb-4">
                                    <button type="submit" class="btn btn-primary px-4 fw-semibold"><i class="bi bi-save me-1"></i>Save Changes</button>
                                </div>
                                </form>
                            </c:if>


                            <c:if test="${profileUser.role != 'super_admin'}">
                            <div class="row g-3 mb-4">
                                <div class="col-md-6">
                                    <label for="institution" class="form-label fw-semibold small text-dark">Institution / University</label>
                                    <div class="input-group">
                                        <span class="input-group-text bg-white"><i class="bi bi-building text-muted"></i></span>
                                        <c:choose>
                                            <c:when test="${profileUser.role == 'teacher' || profileUser.role == 'academic_admin'}">
                                                <input type="text" class="form-control bg-light" id="institution"
                                                       value="${fn:escapeXml(profileUser.institution)}" disabled
                                                       title="Institution is assigned by the Super Admin">
                                            </c:when>
                                            <c:otherwise>
                                                <input type="text" class="form-control bg-light" id="institution"
                                                       value="${fn:escapeXml(profileUser.institution)}" disabled>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                    <c:if test="${profileUser.role == 'teacher' || profileUser.role == 'academic_admin'}">
                                        <div class="form-text text-muted small"><i class="bi bi-lock me-1"></i>Assigned by Super Admin</div>
                                    </c:if>
                                </div>
                                <c:if test="${profileUser.role == 'user' || (profileUser.role == 'teacher' && not empty profileUser.department)}">
                                <div class="col-md-6">
                                    <label for="department" class="form-label fw-semibold small text-dark">Department / Major</label>
                                    <div class="input-group">
                                        <span class="input-group-text bg-white"><i class="bi bi-mortarboard text-muted"></i></span>
                                        <c:choose>
                                            <c:when test="${profileUser.role == 'teacher'}">
                                                <input type="text" class="form-control bg-light" id="department"
                                                       value="${fn:escapeXml(not empty profileUser.departmentName ? profileUser.departmentName : profileUser.department)}" disabled
                                                       title="Department is assigned by the Super Admin">
                                            </c:when>
                                            <c:otherwise>
                                                <input type="text" class="form-control bg-light" id="department"
                                                       value="${fn:escapeXml(not empty profileUser.departmentName ? profileUser.departmentName : profileUser.department)}" disabled>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                    <c:if test="${profileUser.role == 'teacher'}">
                                        <div class="form-text text-muted small"><i class="bi bi-lock me-1"></i>Assigned by Super Admin</div>
                                    </c:if>
                                </div>
                                </c:if>
                            </div>

                            <c:if test="${profileUser.role == 'user'}">
                            <div class="row g-3 mb-4">
                                <div class="col-md-6">
                                    <label for="admission_number" class="form-label fw-semibold small text-dark">Admission Number</label>
                                    <div class="input-group">
                                        <span class="input-group-text bg-white"><i class="bi bi-hash text-muted"></i></span>
                                        <input type="text" class="form-control bg-light" id="admission_number"
                                               value="${fn:escapeXml(profileUser.admissionNumber)}" disabled>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <label for="register_number" class="form-label fw-semibold small text-dark">Register Number</label>
                                    <div class="input-group">
                                        <span class="input-group-text bg-white"><i class="bi bi-card-text text-muted"></i></span>
                                        <input type="text" class="form-control bg-light" id="register_number"
                                               value="${fn:escapeXml(profileUser.registerNumber)}" disabled>
                                    </div>
                                </div>
                            </div>
                            </c:if>
                            </c:if>

                        </div>
                    </div>

                </div>

            <!-- Change Password Section -->
            <div class="row g-4 mt-2">
                <div class="col-lg-8 offset-lg-4">
                    <div class="card border-0 shadow-sm p-4">
                        <h5 class="fw-bold mb-4 border-bottom pb-3" style="color: var(--cb-dark);">
                            <i class="bi bi-shield-lock me-2" style="color: var(--cb-primary);"></i>Change Password
                        </h5>

                        <form action="${pageContext.request.contextPath}/change-password" method="POST" id="changePasswordForm">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                            <div class="row g-3 mb-3">
                                <div class="col-12">
                                    <label for="currentPassword" class="form-label fw-semibold small text-dark">Current Password <span class="text-danger">*</span></label>
                                    <div class="password-field-wrapper">
                                        <div class="input-group">
                                            <span class="input-group-text bg-white"><i class="bi bi-lock text-muted"></i></span>
                                            <input type="password" class="form-control" id="currentPassword" name="currentPassword"
                                                   placeholder="Enter your current password" required minlength="6">
                                            <button type="button" class="password-toggle-btn" data-target="currentPassword" aria-label="Show password">
                                                <i class="bi bi-eye"></i>
                                            </button>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div class="row g-3 mb-3">
                                <div class="col-md-6">
                                    <label for="newPassword" class="form-label fw-semibold small text-dark">New Password <span class="text-danger">*</span></label>
                                    <div class="password-field-wrapper" data-validate="true" data-min-length="6">
                                        <div class="input-group">
                                            <span class="input-group-text bg-white"><i class="bi bi-key text-muted"></i></span>
                                            <input type="password" class="form-control" id="newPassword" name="newPassword"
                                                   placeholder="At least 6 characters" required minlength="6">
                                            <button type="button" class="password-toggle-btn" data-target="newPassword" aria-label="Show password">
                                                <i class="bi bi-eye"></i>
                                            </button>
                                        </div>
                                        <div class="password-validation-feedback"></div>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <label for="confirmNewPassword" class="form-label fw-semibold small text-dark">Confirm New Password <span class="text-danger">*</span></label>
                                    <div class="password-field-wrapper" data-validate="true" data-min-length="6" data-match-target="newPassword">
                                        <div class="input-group">
                                            <span class="input-group-text bg-white"><i class="bi bi-key-fill text-muted"></i></span>
                                            <input type="password" class="form-control" id="confirmNewPassword" name="confirmNewPassword"
                                                   placeholder="Re-enter new password" required minlength="6">
                                            <button type="button" class="password-toggle-btn" data-target="confirmNewPassword" aria-label="Show password">
                                                <i class="bi bi-eye"></i>
                                            </button>
                                        </div>
                                        <div class="password-validation-feedback"></div>
                                    </div>
                                    <div id="passwordMatchError" class="invalid-feedback">Passwords do not match.</div>
                                </div>
                            </div>

                            <div class="d-flex justify-content-end gap-2 pt-2">
                                <button type="submit" class="btn btn-primary px-4 fw-semibold" id="changePasswordBtn">
                                    <i class="bi bi-shield-check me-1"></i>Update Password
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>

        </main>

        <script src="js/password-utils.js"></script>

<script>
            // Password change form: client-side match validation
            (function() {
                var form = document.getElementById('changePasswordForm');
                if (!form) return;

                var newPwd = document.getElementById('newPassword');
                var confirmPwd = document.getElementById('confirmNewPassword');
                var errorDiv = document.getElementById('passwordMatchError');

                function checkMatch() {
                    if (confirmPwd.value && newPwd.value !== confirmPwd.value) {
                        confirmPwd.classList.add('is-invalid');
                        errorDiv.style.display = 'block';
                    } else {
                        confirmPwd.classList.remove('is-invalid');
                        errorDiv.style.display = 'none';
                    }
                }

                newPwd.addEventListener('input', checkMatch);
                confirmPwd.addEventListener('input', checkMatch);

                form.addEventListener('submit', function(e) {
                    if (newPwd.value !== confirmPwd.value) {
                        e.preventDefault();
                        confirmPwd.classList.add('is-invalid');
                        errorDiv.style.display = 'block';
                        confirmPwd.focus();
                    }
                });
            })();
        </script>

        <jsp:include page="includes/footer.jsp" />

<!-- Crop Modal -->
<div class="modal fade" id="cropModal" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content border-0 shadow" style="border-radius: var(--cb-radius);">
      <div class="modal-header border-bottom-0">
        <h5 class="modal-title fw-bold">Crop Profile Photo</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>
      <div class="modal-body p-0 bg-light d-flex justify-content-center align-items-center" style="min-height: 300px; max-height: 60vh; overflow: hidden;">
        <img id="imageToCrop" src="" style="max-width: 100%; display: block;">
      </div>
      <div class="modal-footer border-top-0 pt-3 pb-4">
        <button type="button" class="btn btn-light rounded-pill px-4" data-bs-dismiss="modal">Cancel</button>
        <button type="button" id="saveCropBtn" class="btn btn-primary rounded-pill px-4 shadow-sm" onclick="cropAndSave()">Crop & Save</button>
      </div>
    </div>
  </div>
</div>

<script>
(function() {
    // --- Avatar Auto Save, Crop, and Remove Logic ---
    // This script runs AFTER footer.jsp which loads Bootstrap JS,
    // so bootstrap is guaranteed to be available.
    var cropper = null;
    var avatarInput = document.getElementById('avatarFileInput');
    var imageToCrop = document.getElementById('imageToCrop');
    var cropModalEl = document.getElementById('cropModal');
    var cropModal = null;

    // Initialize Bootstrap Modal - bootstrap is loaded by footer.jsp above
    if (cropModalEl && typeof bootstrap !== 'undefined') {
        cropModal = new bootstrap.Modal(cropModalEl);
    }

    // File input change handler
    if (avatarInput) {
        avatarInput.addEventListener('change', function(e) {
            var files = e.target.files;
            if (files && files.length > 0) {
                var file = files[0];
                var reader = new FileReader();
                reader.onload = function(event) {
                    imageToCrop.src = event.target.result;
                    if (cropModal) {
                        cropModal.show();
                    } else {
                        alert('Error: Could not open crop dialog. Please refresh the page and try again.');
                    }
                };
                reader.readAsDataURL(file);
            }
            // Clear input so same file can be selected again
            avatarInput.value = '';
        });
    }

    // When crop modal is shown, initialize Cropper
    if (cropModalEl) {
        cropModalEl.addEventListener('shown.bs.modal', function() {
            if (typeof Cropper !== 'undefined') {
                cropper = new Cropper(imageToCrop, {
                    aspectRatio: 1,
                    viewMode: 1,
                    autoCropArea: 1
                });
            }
        });

        cropModalEl.addEventListener('hidden.bs.modal', function() {
            if (cropper) {
                cropper.destroy();
                cropper = null;
            }
        });
    }

    // Expose functions globally for onclick handlers
    window.cropAndSave = function() {
        if (!cropper) return;

        var saveBtn = document.getElementById('saveCropBtn');
        saveBtn.disabled = true;
        saveBtn.innerHTML = '<span class="spinner-border spinner-border-sm" role="status" aria-hidden="true"></span> Saving...';

        cropper.getCroppedCanvas({
            width: 300,
            height: 300
        }).toBlob(function(blob) {
            var formData = new FormData();
            formData.append('avatarFile', blob, 'avatar.png');
            formData.append('csrf_token', '${sessionScope.csrfToken}');

            fetch('${pageContext.request.contextPath}/avatar/update', {
                method: 'POST',
                body: formData
            })
            .then(function(response) { return response.json(); })
            .then(function(data) {
                if (data.success) {
                    if (cropModal) cropModal.hide();
                    location.reload();
                } else {
                    alert('Upload failed: ' + data.error);
                }
            })
            .catch(function(error) {
                console.error('Error:', error);
                alert('Upload failed due to network error.');
            })
            .finally(function() {
                saveBtn.disabled = false;
                saveBtn.innerHTML = 'Crop & Save';
            });
        }, 'image/png');
    };

    window.removeAvatar = function() {
        if (!confirm('Are you sure you want to remove your profile photo?')) return;

        var formData = new URLSearchParams();
        formData.append('csrf_token', '${sessionScope.csrfToken}');

        fetch('${pageContext.request.contextPath}/avatar/update?action=remove', {
            method: 'POST',
            body: formData
        })
        .then(function(response) { return response.json(); })
        .then(function(data) {
            if (data.success) {
                location.reload();
            } else {
                alert('Failed to remove photo.');
            }
        })
        .catch(function(error) { console.error('Error:', error); });
    };
})();
</script>
