# AchieveVault: Test Report

**Date:** 2026-12-26  **Build:** working tree on `main` (commit 09bc653 plus uncommitted changes)
**Environment:** Windows 11, Java 25.0.2, Tomcat 11.0.18, MySQL 8.0, Chrome 159, Python 3.10 / pytest 9.1.1 / Selenium 4.48

## Summary

| Level | Tool / location | Result |
|---|---|---|
| Unit | `tests/java/UnitTests.java` (plain-Java runner, mocked Servlet API) | **39 / 39 passed** (29/30 before the fixes) |
| Integration | `tests/java/IntegrationTests.java` (real DAOs + MySQL) | **21 / 21 passed** |
| Smoke | `tests/smoke_sanity.py smoke` (HTTP) | **11 / 11 passed** |
| Sanity | `tests/smoke_sanity.py sanity` (HTTP) | **44 / 44 passed** (includes 2 new multipart CSRF checks) |
| E2E | `tests/test_0*.py` (Selenium + pytest) | **112 / 112 passed** before and after the CSRF fix |
| E2E workflows | `tests/test_09_workflows.py` (Selenium, multi-role) | **8 / 8 passed** after the fixes (before: 5 passed, 2 expected failures pinning bugs 2 and 3) |
| Full E2E (120 tests) | `HEADLESS=1 py -3.10 -m pytest` | **120 / 120 passed** after all fixes (an earlier visible-window run had 2 intermittent `test_02` failures, which `HEADLESS=1` avoids) |
| Regression | All suites run again + E2E compared with the committed baseline | **0 regressions**; 1 previously failing test now passes |

## Defects found

1. **CSRF bypass via forged multipart requests (security, medium). FIXED.** `CsrfFilter` skipped
   token validation for every `multipart/form-data` POST. The four real upload servlets
   (Achievement, AdminBulkImport, AvatarUpdate, Profile) check the token themselves, so they were safe.
   Every other servlet was exposed: a forged POST that claims to be multipart, with its parameters in the
   query string, got past the filter. This was confirmed against the running app, where a tokenless
   `POST /goals?action=insert&...` created a goal.
   **Fix:** the filter now validates multipart requests too. Tomcat parses `@MultipartConfig` parts on
   `getParameter()`, so the hidden `csrf_token` field is readable in the filter. The filter also accepts an
   `X-CSRF-Token` header and compares tokens in constant time.
   **Verified:** a forged multipart goal insert returns 403. A real certificate upload still works (stored,
   listed, and downloaded byte-identical). Avatar upload still works and returns 403 without a token.
   Unit tests are 33/33, and the sanity check `forged multipart POST without csrf_token is blocked` passes.

2. **Stored and reflected XSS (security, high). FIXED.** Student-entered text (titles, descriptions,
   names, emails and so on) was printed raw in 33 JSPs. `admin_dashboard.jsp` was the worst: a student's
   `<img onerror=…>` title ran script for every teacher or admin who opened the review queue. `${param.error}`
   was also printed raw on two admin pages.
   **Fix:** every user-controlled EL output is now wrapped in `fn:escapeXml(...)`: 243 expressions in 28 JSPs,
   applied by a script and reviewed. Seven inline `onclick="fn('${name}')"` handlers now pass values through
   HTML-escaped `data-*` attributes; their old `.replace("'")` escaping broke on a backslash. Two `<script>`
   blocks read the institution name from a `data-*` attribute instead of a JS string. Chart labels use a
   new `ServletUtils.jsString()`, which escapes `\`, quotes, line breaks and `<>&`.
   **Verified:** all 39 JSPs compile. Payloads in the title and description render as text with no script
   execution for the teacher, the admin, or on the admin student profile. Analytics charts render with no JS
   errors, and the superadmin reset-password modal still receives the name through `data-*`. There are 6 new
   `jsString` unit tests.
3. **Approval could skip teacher review (business logic, medium). FIXED.** `AdminServlet.doPost` now
   only lets teachers act on `pending` items from students in their own groups, and only lets admins act
   on `forwarded` items. Anything else redirects with `error=invalid_status` or `error=access`, and the
   dashboard explains why. Regression tests: `test_admin_cannot_approve_unforwarded` and
   `test_teacher_cannot_reprocess_rejected`.
4. **Approval/rejection notifications are never shown (functional, low). OPEN.** `AdminServlet` creates a
   notification and `DashboardServlet` loads `unreadNotifications`, but no JSP renders them.

## Coverage by level

- **Unit:** PasswordUtils (PBKDF2 format, random salt, verify, malformed input, compatibility with the
  Python seeder, password policy), AuthUtils role guard, CsrfFilter, SecurityHeadersFilter (HSTS only over HTTPS),
  FileEncryptionUtil (AES-GCM round trip, random IV, tamper detection).
- **Integration:** DB connection, presence of the 9 core tables, UserDAO (register, lookup, hashed storage,
  hash not exposed by the DAO, login success and failure, SQL-injection input, deactivate/activate, duplicate email
  rejected), CategoryDAO, the AchievementDAO workflow `pending → forwarded → approved (+15 pts)`,
  points totals, status counts, delete. All test data is created with an `it_` prefix and removed afterwards.
- **Smoke:** public pages load, all 4 roles log in and reach their landing page.
- **Sanity:** login error path, security headers, anonymous and wrong-role access blocked on protected URLs,
  CSRF enforced on urlencoded POSTs, CSRF tokens rendered, 25 role pages render with no 500 errors or stack traces, logout.
- **E2E:** the existing 112-test Selenium suite (authentication, each role's dashboard, achievements, analytics,
  access control, profile).
- **E2E workflows** (`test_09_workflows.py`, real browser across roles): student submits with a certificate →
  teacher forwards → admin sees the certificate (download byte-identical), and the point rule pre-fills 25 →
  admin approves → student sees Approved, +25 pts, and the dashboard total rises by 25. Also covered: admin
  overriding points, teacher reject (never reaches the admin), admin reject, and a student unable to
  forward/approve their own item. Three regression tests cover bugs 2 and 3 (originally `xfail` tests pinning the bugs). The module fixture creates a temporary group, a
  teacher assignment and a point rule in MySQL and deletes them afterwards (it needs `DB_USER`/`DB_PASSWORD`
  and skips without them).

## Regression comparison (E2E, against `tests/reports/report.html` at HEAD)

- Pass → fail: none
- Fail → pass: `test_03_student_achievements.py::TestAnalyticsPage::test_analytics_page_loads`.
  This was fixed by a change to the test (an explicit wait instead of an immediate lookup), not to the app.

## Notes

- **Flaky visible-window runs.** The app fades every page in (`fadeInUp` in `style.css`). When Chrome's window is
  covered, Chrome pauses that animation, content stays at opacity 0, and Selenium reads empty text. `conftest.py`
  now passes flags that stop Chrome throttling covered windows, and supports `HEADLESS=1`. `test_09_workflows.py`
  also turns animations off on every page. The older test files can still flake this way occasionally
  (`test_02` did once).

- The Selenium accounts were missing from the DB. They were seeded with `tests/seed_test_data.py`.
- Self-registration is disabled by design (`RegisterServlet`), so `register.jsp` does not exist.
- The root `pytest_output.txt` does not match this suite: it lists 8 tests in files that do not exist,
  such as `test_02_dashboard.py`. Don't use it as evidence; use `tests/reports/report.html` instead.

## How to re-run

```
deploy.bat   (then start Tomcat)
py -3.10 tests/seed_test_data.py
py -3.10 tests/smoke_sanity.py smoke
py -3.10 tests/smoke_sanity.py sanity
py -3.10 -m pytest
```
To run the Java tests, compile `src/main/java` and `tests/java` against Tomcat's `servlet-api.jar` and `WEB-INF/lib/*`,
then run `java UnitTests` and `java IntegrationTests`. They need `DB_USER`, `DB_PASSWORD` and `ACHIEVEVAULT_ENCRYPTION_KEY` set.
