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
                            <li class="breadcrumb-item active" aria-current="page">Add New</li>
                        </ol>
                    </nav>
                    <h1 class="h2 fw-bold" style="color: var(--jm-dark-blue);">Record Achievement</h1>
                </div>
                <div class="btn-toolbar mb-2 mb-md-0">
                    <a href="achievements" class="btn btn-sm btn-outline-secondary d-flex align-items-center gap-2">
                        <i class="bi bi-x-lg"></i> Cancel
                    </a>
                </div>
            </div>

            <!-- Add Form with multipart support -->
            <div class="card p-4 border-0 shadow-sm mx-auto" style="max-width: 800px;">
                <form action="achievements" method="POST" enctype="multipart/form-data">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrfToken}">
                    <input type="hidden" name="action" value="insert">

                    <h5 class="fw-bold mb-4 border-bottom pb-2">Achievement Details</h5>

                    <div class="row gx-4 mb-3">
                        <div class="col-md-12 mb-3">
                            <label for="title" class="form-label fw-semibold small text-dark">Achievement Title <span
                                    class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="title" name="title"
                                placeholder="e.g. 1st Place in State Hackathon" required>
                        </div>
                    </div>

                    <div class="row gx-4 mb-3">
                        <div class="col-md-6 mb-3">
                            <label for="categoryId" class="form-label fw-semibold small text-dark">Category <span
                                    class="text-danger">*</span></label>
                            <select class="form-select" id="categoryId" name="categoryId" required onchange="var t = this.options[this.selectedIndex].dataset.type || ''; document.getElementById('type_display').value = t; document.getElementById('type_hidden').value = t;">
                                <option value="" disabled selected>Select category</option>
                                <c:forEach var="c" items="${categories}">
                                    <option value="${c.id}" data-type="${c.type}">${fn:escapeXml(c.name)}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label for="type" class="form-label fw-semibold small text-dark">Type <span
                                    class="text-danger">*</span></label>
                            <select class="form-select bg-light" id="type_display" disabled>
                                <option value="" disabled selected>Select type</option>
                                <option value="academic">Academic</option>
                                <option value="extracurricular">Extracurricular</option>
                                <option value="professional">Professional</option>
                            </select>
                            <input type="hidden" id="type_hidden" name="type" value="">
                        </div>
                    </div>

                    <div class="row gx-4 mb-3">
                        <div class="col-md-6 mb-3">
                            <label for="date" class="form-label fw-semibold small text-dark">Date Achieved <span
                                    class="text-danger">*</span></label>
                            <input type="date" class="form-control" id="date" name="date" required>
                        </div>
                    </div>

                    <!-- Certificate File Upload -->
                    <div class="mb-4">
                        <label for="certificateFile" class="form-label fw-semibold small text-dark">
                            <i class="bi bi-cloud-arrow-up me-1"></i>Upload Certificate / Document <span class="text-danger">*</span>
                        </label>
                        <div class="upload-zone border border-2 border-dashed rounded-3 p-4 text-center bg-light position-relative"
                             id="uploadZone"
                             style="cursor: pointer; transition: all 0.2s ease;">
                            <input type="file" class="position-absolute w-100 h-100 opacity-0" 
                                   id="certificateFile" name="certificateFile"
                                   accept=".pdf,.jpg,.jpeg,.png,.gif,.doc,.docx"
                                   style="top:0;left:0;cursor:pointer;"
                                   onchange="showFileInfo(this)" required>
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
                            placeholder="Describe your accomplishment..."></textarea>
                    </div>


                    <div class="mb-4">
                        <div class="form-check form-switch mb-3">
                            <input class="form-check-input" type="checkbox" role="switch" id="isPrizeWinning"
                                name="isPrizeWinning" value="true" onchange="togglePrizeDropdown()">
                            <label class="form-check-label small fw-semibold text-dark ms-1" for="isPrizeWinning">
                                Is this a prize-winning certificate / achievement?
                            </label>
                        </div>
                        <div id="prizeRankContainer" class="d-none">
                            <label for="prizeRank" class="form-label fw-semibold small text-dark">Prize Rank</label>
                            <select class="form-select" id="prizeRank" name="prizeRank">
                                <option value="" disabled selected>Select prize rank</option>
                                <option value="First Prize">First Prize</option>
                                <option value="Second Prize">Second Prize</option>
                                <option value="Third Prize">Third Prize</option>
                            </select>
                        </div>
                    </div>

                    <hr class="text-muted mb-4">

                    <div class="d-flex justify-content-end gap-2">
                        <a href="achievements" class="btn btn-light border px-4">Cancel</a>
                        <button type="submit" class="btn btn-primary px-4 fw-semibold">Save Achievement</button>
                    </div>
                </form>
            </div>
        </main>

        <script>
            // Set default date to today
            document.getElementById('date').valueAsDate = new Date();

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
                    var maxSize = 10 * 1024 * 1024; // 10 MB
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

            // Drag & drop visual feedback
            var zone = document.getElementById('uploadZone');
            zone.addEventListener('dragover', function(e) {
                e.preventDefault();
                this.classList.add('bg-primary', 'bg-opacity-10');
            });
            zone.addEventListener('dragleave', function(e) {
                this.classList.remove('bg-primary', 'bg-opacity-10');
            });
            zone.addEventListener('drop', function(e) {
                this.classList.remove('bg-primary', 'bg-opacity-10');
            });
        </script>

        <jsp:include page="includes/footer.jsp" />