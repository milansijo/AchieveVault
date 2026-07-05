/**
 * password-utils.js — Reusable password show/hide toggle and validation.
 *
 * Usage:
 *   1. Wrap each password <input> in a container with class "password-field-wrapper".
 *   2. Add a toggle button inside the same wrapper:
 *        <button type="button" class="password-toggle-btn" data-target="inputId">
 *          <i class="bi bi-eye"></i>
 *        </button>
 *   3. For live min-length validation, add data-validate="true" and
 *      data-min-length="6" (or any number) to the wrapper.
 *      Place a <div class="password-validation-feedback"> inside for messages.
 *   4. For a confirm password field, add data-match-target="idOfPasswordField" to
 *      its wrapper. It will automatically check if the values match.
 *   5. Include this script at the bottom of your page.
 *
 * Everything auto-initialises on DOMContentLoaded.
 */
(function () {
    'use strict';

    var MIN_LENGTH_DEFAULT = 6;

    /* ================================================================
     *  SHOW / HIDE  TOGGLE
     * ================================================================ */
    function initToggles() {
        var buttons = document.querySelectorAll('.password-toggle-btn');
        buttons.forEach(function (btn) {
            // Prevent duplicate bindings
            if (btn.dataset._bound) return;
            btn.dataset._bound = '1';

            btn.addEventListener('click', function () {
                var targetId = btn.getAttribute('data-target');
                var input = document.getElementById(targetId);
                if (!input) return;

                var icon = btn.querySelector('i');
                if (input.type === 'password') {
                    input.type = 'text';
                    if (icon) { icon.className = 'bi bi-eye-slash'; }
                    btn.setAttribute('aria-label', 'Hide password');
                } else {
                    input.type = 'password';
                    if (icon) { icon.className = 'bi bi-eye'; }
                    btn.setAttribute('aria-label', 'Show password');
                }
            });
        });
    }

    /* ================================================================
     *  LIVE  MIN-LENGTH  VALIDATION
     * ================================================================ */
    function initValidation() {
        var wrappers = document.querySelectorAll('.password-field-wrapper[data-validate="true"]');
        wrappers.forEach(function (wrapper) {
            if (wrapper.dataset._vbound) return;
            wrapper.dataset._vbound = '1';

            var input = wrapper.querySelector('input[type="password"], input[type="text"]');
            if (!input) return;

            var minLen = parseInt(wrapper.getAttribute('data-min-length'), 10) || MIN_LENGTH_DEFAULT;
            var feedback = wrapper.querySelector('.password-validation-feedback');

            // Create feedback element if not present
            if (!feedback) {
                feedback = document.createElement('div');
                feedback.className = 'password-validation-feedback';
                wrapper.appendChild(feedback);
            }

            function validate() {
                var val = input.value;
                if (val.length === 0) {
                    // Empty — clear feedback
                    feedback.textContent = '';
                    feedback.className = 'password-validation-feedback';
                    input.classList.remove('is-invalid', 'is-valid');
                } else if (val.length < minLen) {
                    feedback.innerHTML = '<i class="bi bi-x-circle-fill me-1"></i>Must be more than ' + minLen + ' characters';
                    feedback.className = 'password-validation-feedback pwd-feedback-invalid';
                    input.classList.add('is-invalid');
                    input.classList.remove('is-valid');
                } else {
                    var matchTargetId = wrapper.getAttribute('data-match-target');
                    if (matchTargetId) {
                        var targetInput = document.getElementById(matchTargetId);
                        if (targetInput && val !== targetInput.value) {
                            feedback.innerHTML = '<i class="bi bi-x-circle-fill me-1"></i>Passwords do not match';
                            feedback.className = 'password-validation-feedback pwd-feedback-invalid';
                            input.classList.add('is-invalid');
                            input.classList.remove('is-valid');
                            return;
                        }
                    }
                    feedback.innerHTML = '<i class="bi bi-check-circle-fill me-1"></i>Password OK';
                    feedback.className = 'password-validation-feedback pwd-feedback-valid';
                    input.classList.remove('is-invalid');
                    input.classList.add('is-valid');
                }
            }

            input.addEventListener('input', validate);
            
            var matchTargetId = wrapper.getAttribute('data-match-target');
            if (matchTargetId) {
                var targetInput = document.getElementById(matchTargetId);
                if (targetInput) {
                    // Re-validate this field when the target field changes
                    targetInput.addEventListener('input', function() {
                        if (input.value.length > 0) validate();
                    });
                }
            }

            // Also run once on load in case the field is pre-filled
            if (input.value.length > 0) validate();
        });
    }

    /* ================================================================
     *  FORM  SUBMIT  GUARD
     * ================================================================ */
    function initSubmitGuards() {
        var wrappers = document.querySelectorAll('.password-field-wrapper[data-validate="true"]');
        var formMap = {};

        wrappers.forEach(function (wrapper) {
            var input = wrapper.querySelector('input[type="password"], input[type="text"]');
            if (!input || !input.form) return;

            var formId = input.form.id || input.form.action || 'anon';
            if (formMap[formId]) return; // already guarded
            formMap[formId] = true;

            var form = input.form;
            if (form.dataset._pwdGuard) return;
            form.dataset._pwdGuard = '1';

            form.addEventListener('submit', function (e) {
                // Re-check all validated password fields in this form
                var formWrappers = form.querySelectorAll('.password-field-wrapper[data-validate="true"]');
                var valid = true;

                formWrappers.forEach(function (fw) {
                    var fi = fw.querySelector('input[type="password"], input[type="text"]');
                    if (!fi) return;
                    var minLen = parseInt(fw.getAttribute('data-min-length'), 10) || MIN_LENGTH_DEFAULT;
                    if (fi.value.length > 0 && fi.value.length < minLen) {
                        valid = false;
                        fi.classList.add('is-invalid');
                        fi.focus();
                    } else if (fi.value.length >= minLen) {
                        var matchTargetId = fw.getAttribute('data-match-target');
                        if (matchTargetId) {
                            var targetInput = document.getElementById(matchTargetId);
                            if (targetInput && fi.value !== targetInput.value) {
                                valid = false;
                                fi.classList.add('is-invalid');
                                fi.focus();
                            }
                        }
                    }
                });

                if (!valid) {
                    e.preventDefault();
                    e.stopPropagation();
                }
            });
        });
    }

    /* ================================================================
     *  BOOTSTRAP
     * ================================================================ */
    function init() {
        initToggles();
        initValidation();
        initSubmitGuards();
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', init);
    } else {
        init();
    }

    // Expose for dynamic content
    window.PasswordUtils = { init: init };
})();
