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
                            <li class="breadcrumb-item"><a href="achievements"
                                    class="text-decoration-none">Achievements</a></li>
                            <li class="breadcrumb-item active" aria-current="page">Edit Achievement</li>
                        </ol>
                    </nav>
                    <h1 class="h2 fw-bold" style="color: var(--jm-dark-blue);">Edit Record</h1>
                </div>
                <div class="btn-toolbar mb-2 mb-md-0">
                    <a href="achievements" class="btn btn-sm btn-outline-secondary d-flex align-items-center gap-2">
                        <i class="bi bi-x-lg"></i> Cancel
                    </a>
                </div>
            </div>

            <!-- Edit Form with multipart support -->
            <div class="card p-4 border-0 shadow-sm mx-auto" style="max-width: 800px;">
                <form action="achievements" method="POST" enctype="multipart/form-data">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="id" value="${achievement.id}">
                    <input type="hidden" name="status" value="${achievement.status}">

                    <h5 class="fw-bold mb-4 border-bottom pb-2">Achievement Details</h5>

                    <div class="row gx-4 mb-3">
                        <div class="col-md-12 mb-3">
                            <label for="title" class="form-label fw-semibold small text-dark">Achievement Title <span
                                    class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="title" name="title" value="<c:out value='${achievement.title}' />"
                                required>
                        </div>
                    </div>

                    <div class="row gx-4 mb-3">
                        <div class="col-md-6 mb-3">
                            <label for="categoryId" class="form-label fw-semibold small text-dark">Category <span
                                    class="text-danger">*</span></label>
                            <select class="form-select" id="categoryId" name="categoryId" required onchange="var t = this.options[this.selectedIndex].dataset.type || ''; document.getElementById('type_display').value = t; document.getElementById('type_hidden').value = t;">
                                <c:forEach var="c" items="${categories}">
                                    <option value="${c.id}" data-type="${c.type}" ${achievement.categoryId==c.id ? 'selected' : '' }>${fn:escapeXml(c.name)}
                                    </option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label for="type" class="form-label fw-semibold small text-dark">Type <span
                                    class="text-danger">*</span></label>
                            <select class="form-select bg-light" id="type_display" disabled>
                                <option value="academic" ${achievement.type=='academic' ? 'selected' : '' }>Academic</option>
                                <option value="extracurricular" ${achievement.type=='extracurricular' ? 'selected' : ''}>Extracurricular</option>
                                <option value="professional" ${achievement.type=='professional' ? 'selected' : '' }>Professional</option>
                            </select>
                            <input type="hidden" id="type_hidden" name="type" value="${achievement.type}">
                        </div>
                    </div>

                    <div class="row gx-4 mb-3">
                        <div class="col-md-6 mb-3">
                            <label for="date" class="form-label fw-semibold small text-dark">Date Achieved <span
                                    class="text-danger">*</span></label>
                            <input type="date" class="form-control" id="date" name="date" value="${achievement.date}"
                                required>
                        </div>
                    </div>

                    <!-- Current File Display -->
                    <c:if test="${not empty achievement.fileName}">
                        <div class="mb-3">
                            <label class="form-label fw-semibold small text-dark">Current Certificate</label>
                            <div class="border rounded-3 p-3 bg-light d-flex align-items-center justify-content-between">
                                <div class="d-flex align-items-center">
                                    <c:choose>
                                        <c:when test="${achievement.fileType != null && achievement.fileType.startsWith('image/')}">
                                            <i class="bi bi-file-earmark-image fs-3 text-info me-3"></i>
                                        </c:when>
                                        <c:when test="${achievement.fileType == 'application/pdf'}">
                                            <i class="bi bi-file-earmark-pdf fs-3 text-danger me-3"></i>
                                        </c:when>
                                        <c:otherwise>
                                            <i class="bi bi-file-earmark fs-3 text-primary me-3"></i>
                                        </c:otherwise>
                                    </c:choose>
                                    <div>
                                        <h6 class="mb-0 fw-semibold">${fn:escapeXml(achievement.fileName)}</h6>
                                        <span class="small text-muted">${achievement.formattedFileSize}</span>
                                    </div>
                                </div>
                                <a href="files/certificate?id=${achievement.id}" 
                                   class="btn btn-sm btn-outline-primary">
                                    <i class="bi bi-download me-1"></i>Download
                                </a>
                            </div>
                        </div>
                    </c:if>

                    <!-- Certificate File Upload (new or replacement) -->
                    <div class="mb-4">
                        <label for="certificateFile" class="form-label fw-semibold small text-dark">
                            <i class="bi bi-cloud-arrow-up me-1"></i>
                            <c:choose>
                                <c:when test="${not empty achievement.fileName}">
                                    Replace Certificate (optional)
                                </c:when>
                                <c:otherwise>
                                    Upload Certificate / Document <span class="text-danger">*</span>
                                </c:otherwise>
                            </c:choose>
                        </label>
                        <div class="upload-zone border border-2 border-dashed rounded-3 p-4 text-center bg-light position-relative"
                             id="uploadZone"
                             style="cursor: pointer; transition: all 0.2s ease;">
                            <input type="file" class="position-absolute w-100 h-100 opacity-0"
                                   id="certificateFile" name="certificateFile"
                                   accept=".pdf,.jpg,.jpeg,.png,.gif,.doc,.docx"
                                   style="top:0;left:0;cursor:pointer;"
                                   onchange="showFileInfo(this)" ${fn:escapeXml(not empty achievement.fileName ? '' : 'required')}>
                            <div id="uploadPlaceholder">
                                <i class="bi bi-file-earmark-arrow-up fs-1 text-primary opacity-75"></i>
                                <p class="mb-1 fw-semibold text-dark mt-2">Click to upload or drag & drop</p>
                                <p class="small text-muted mb-0">PDF, JPG, PNG, GIF, DOC/DOCX (Max 10 MB)</p>
                            </div>
                            <div id="fileInfo" class="d-none">
                                <i class="bi bi-file-earmark-check fs-1 text-success"></i>
                                <p class="mb-0 fw-semibold text-dark mt-2" id="fileNameDisplay"></p>
                                <p class="small text-muted mb-0" id="fileSizeDisplay"></p>
                                <button type="button" class="btn btn-sm btn-outline-danger mt-2" onclick="clearFile()">
                                    <i class="bi bi-x-lg me-1"></i>Remove
                                </button>
                            </div>
                        </div>
                    </div>

                    <div class="mb-4">
                        <label for="description" class="form-label fw-semibold small text-dark">Brief Description <span
                                class="text-muted fw-normal">(Optional)</span></label>
                        <textarea class="form-control" id="description" name="description" rows="3"
                            >${fn:escapeXml(achievement.description)}</textarea>
                    </div>


                    <div class="mb-4">
                        <div class="form-check form-switch mb-3">
                            <input class="form-check-input" type="checkbox" role="switch" id="isPrizeWinning"
                                name="isPrizeWinning" value="true" onchange="togglePrizeDropdown()" ${fn:escapeXml(achievement.prizeRank != null && achievement.prizeRank != '' ? 'checked' : '')}>
                            <label class="form-check-label small fw-semibold text-dark ms-1" for="isPrizeWinning">
                                Is this a prize-winning certificate / achievement?
                            </label>
                        </div>
                        <div id="prizeRankContainer" class="${fn:escapeXml(achievement.prizeRank != null && achievement.prizeRank != '' ? '' : 'd-none')}">
                            <label for="prizeRank" class="form-label fw-semibold small text-dark">Prize Rank</label>
                            <select class="form-select" id="prizeRank" name="prizeRank" ${fn:escapeXml(achievement.prizeRank != null && achievement.prizeRank != '' ? 'required' : '')}>
                                <option value="" disabled ${fn:escapeXml(achievement.prizeRank == null || achievement.prizeRank == '' ? 'selected' : '')}>Select prize rank</option>
                                <option value="First Prize" ${fn:escapeXml(achievement.prizeRank == 'First Prize' ? 'selected' : '')}>First Prize</option>
                                <option value="Second Prize" ${fn:escapeXml(achievement.prizeRank == 'Second Prize' ? 'selected' : '')}>Second Prize</option>
                                <option value="Third Prize" ${fn:escapeXml(achievement.prizeRank == 'Third Prize' ? 'selected' : '')}>Third Prize</option>
                            </select>
                        </div>
                    </div>

                    <hr class="text-muted mb-4">

                    <div class="d-flex justify-content-end gap-2">
                        <a href="achievements" class="btn btn-light border px-4">Cancel</a>
                        <button type="submit" class="btn btn-primary px-4 fw-semibold">Save Changes</button>
                    </div>
                </form>
            </div>
        </main>

        <script>
            function togglePrizeDropdown() {
                var isChecked = document.getElementById('isPrizeWinning').checked;
                var container = document.getElementById('prizeRankContainer');
                var select = document.getElementById('prizeRank');
                if (isChecked) {
                    container.classList.remove('d-none');
                    select.setAttribute('required', 'required');
                } else {
                    container.classList.add('d-none');
                    select.removeAttribute('required');
                    select.value = '';
                }
            }

            function showFileInfo(input) {
                if (input.files && input.files[0]) {
                    var file = input.files[0];
                    var maxSize = 10 * 1024 * 1024;
                    if (file.size > maxSize) {
                        alert('File size exceeds 10 MB limit. Please choose a smaller file.');
                        input.value = '';
                        return;
                    }
                    document.getElementById('uploadPlaceholder').classList.add('d-none');
                    document.getElementById('fileInfo').classList.remove('d-none');
                    document.getElementById('fileNameDisplay').textContent = file.name;
                    var sizeStr = file.size < 1024 ? file.size + ' B' :
                                  file.size < 1024*1024 ? (file.size/1024).toFixed(1) + ' KB' :
                                  (file.size/(1024*1024)).toFixed(1) + ' MB';
                    document.getElementById('fileSizeDisplay').textContent = sizeStr;
                    document.getElementById('uploadZone').classList.remove('border-dashed');
                    document.getElementById('uploadZone').classList.add('border-success');
                }
            }

            function clearFile() {
                document.getElementById('certificateFile').value = '';
                document.getElementById('uploadPlaceholder').classList.remove('d-none');
                document.getElementById('fileInfo').classList.add('d-none');
                document.getElementById('uploadZone').classList.add('border-dashed');
                document.getElementById('uploadZone').classList.remove('border-success');
            }
        </script>

        <jsp:include page="includes/footer.jsp" />