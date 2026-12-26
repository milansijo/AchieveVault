"""
AchieveVault: end-to-end workflow tests (real browser, multiple roles).

Drives the full achievement lifecycle through the UI:
  student submits (with certificate) -> teacher forwards -> admin approves with points
  -> student sees "Approved" and the points on the list and dashboard.
Plus the teacher-reject and admin-reject paths, and two security checks on the flow.

Setup (module fixture, via MySQL): a throw-away student group in "Test Institution"
containing selenium_student and assigned to selenium_teacher, plus a 25-point rule
for the "Academic Competitions" category. Everything is removed afterwards, including
every achievement whose title starts with the run's prefix (deleted through the app so
the uploaded certificate files are deleted too).

Needs the seeded selenium_* users (tests/seed_test_data.py) and DB_USER / DB_PASSWORD
(plus optional DB_HOST / DB_PORT / DB_NAME) in the environment; skips otherwise.
"""

import os
import re
import time
import uuid
from urllib.parse import urljoin

import pytest
import requests
from selenium.webdriver.common.by import By
from selenium.webdriver.common.keys import Keys
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import Select, WebDriverWait

from conftest import BASE_URL, TEST_USERS, perform_login

CATEGORY_ID = "cat-acad-1"          # "Academic Competitions" (global category)
RULE_POINTS = 25
RUN = "WF-" + uuid.uuid4().hex[:6]   # prefix for every achievement this module creates
PDF_BYTES = b"%PDF-1.4\n1 0 obj<<>>endobj\ntrailer<<>>\n%%EOF\n"


# ── Database setup / teardown ───────────────────────────────────────────────

def _db():
    try:
        import mysql.connector
    except ImportError:
        pytest.skip("mysql-connector-python not installed")
    if not os.environ.get("DB_USER") or os.environ.get("DB_PASSWORD") is None:
        pytest.skip("DB_USER / DB_PASSWORD not set: workflow fixture cannot create the test group")
    return mysql.connector.connect(
        host=os.environ.get("DB_HOST", "localhost"),
        port=int(os.environ.get("DB_PORT", "3306")),
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASSWORD"],
        database=os.environ.get("DB_NAME", "jm_achievement_tracker"),
    )


def _user_id(cur, email):
    cur.execute("SELECT id FROM users WHERE email = %s", (email,))
    row = cur.fetchone()
    if not row:
        pytest.skip(f"{email} not seeded: run tests/seed_test_data.py")
    return row[0]


def _requests_session(role):
    """A logged-in requests.Session for HTTP-level steps (cleanup, direct POST probes)."""
    s = requests.Session()
    s.get(f"{BASE_URL}/login.jsp", timeout=10)
    s.post(f"{BASE_URL}/LoginServlet",
           data={"email": TEST_USERS[role]["email"], "password": TEST_USERS[role]["password"]}, timeout=15)
    return s


def _token(s):
    html = s.get(f"{BASE_URL}/goals?action=add", timeout=10).text
    m = re.search(r'name="csrf_token"\s+value="([^"]+)"', html)
    return m.group(1) if m else ""


@pytest.fixture(scope="module")
def workflow_env():
    conn = _db()
    cur = conn.cursor()
    student = _user_id(cur, TEST_USERS["student"]["email"])
    teacher = _user_id(cur, TEST_USERS["teacher"]["email"])
    _user_id(cur, TEST_USERS["academic_admin"]["email"])

    cur.execute("SELECT group_id FROM student_group_members WHERE user_id = %s", (student,))
    existing = cur.fetchone()
    created_group = None
    if existing:
        group_id = existing[0]          # student already grouped: reuse, only add our rows
    else:
        group_id = created_group = "grp-" + RUN.lower()
        cur.execute("INSERT INTO student_groups (id, institution, group_name, course, academic_year) "
                    "VALUES (%s, 'Test Institution', %s, 'Selenium Course', '2026-27')", (group_id, RUN + " group"))
        cur.execute("INSERT INTO student_group_members (id, group_id, user_id) VALUES (%s, %s, %s)",
                    ("sgm-" + RUN.lower(), group_id, student))

    cur.execute("SELECT 1 FROM group_teacher_assignments WHERE group_id=%s AND teacher_id=%s", (group_id, teacher))
    added_assignment = None
    if not cur.fetchone():
        added_assignment = "gta-" + RUN.lower()
        cur.execute("INSERT INTO group_teacher_assignments (id, group_id, teacher_id) VALUES (%s, %s, %s)",
                    (added_assignment, group_id, teacher))

    cur.execute("SELECT id, point_value FROM activity_point_rules WHERE group_id=%s AND category_id=%s",
                (group_id, CATEGORY_ID))
    rule = cur.fetchone()
    added_rule = None
    if rule:
        points = rule[1]
    else:
        added_rule = "apr-" + RUN.lower()
        points = RULE_POINTS
        cur.execute("INSERT INTO activity_point_rules (id, group_id, category_id, point_value) VALUES (%s,%s,%s,%s)",
                    (added_rule, group_id, CATEGORY_ID, RULE_POINTS))
    conn.commit()

    yield {"student_id": student, "points": points}

    # Teardown: delete our achievements through the app (removes certificate files too)
    try:
        s = _requests_session("student")
        tok = _token(s)
        cur.execute("SELECT id FROM achievements WHERE user_id=%s AND title LIKE %s", (student, RUN + "%"))
        for (aid,) in cur.fetchall():
            s.post(f"{BASE_URL}/achievements", data={"csrf_token": tok, "action": "delete", "id": aid}, timeout=15)
    except requests.RequestException:
        pass
    cur.execute("DELETE FROM achievements WHERE user_id=%s AND title LIKE %s", (student, RUN + "%"))
    cur.execute("DELETE FROM notifications WHERE user_id=%s AND message LIKE %s", (student, "%" + RUN + "%"))
    if added_rule:
        cur.execute("DELETE FROM activity_point_rules WHERE id=%s", (added_rule,))
    if added_assignment:
        cur.execute("DELETE FROM group_teacher_assignments WHERE id=%s", (added_assignment,))
    if created_group:
        cur.execute("DELETE FROM student_groups WHERE id=%s", (created_group,))
    conn.commit()
    conn.close()


# ── UI helpers ──────────────────────────────────────────────────────────────

NO_ANIMATIONS_JS = """
(function () {
  var css = '*, *::before, *::after { animation: none !important; transition: none !important; }';
  function add() { var s = document.createElement('style'); s.textContent = css;
                   (document.head || document.documentElement).appendChild(s); }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', add); else add();
})();
"""


@pytest.fixture(autouse=True)
def no_animations(driver):
    """Disable CSS animations/transitions on every page in these tests.

    The app fades pages in (style.css `fadeInUp`) and Bootstrap animates modals. When Chrome
    throttles a covered window, those animations stall at opacity 0 and Selenium treats the
    content as invisible, so the workflow tests timed out at random.
    """
    driver.execute_cdp_cmd("Page.addScriptToEvaluateOnNewDocument", {"source": NO_ANIMATIONS_JS})
    yield


def wait_for(driver, condition, what, timeout=10):
    """WebDriverWait that says where the browser was when it timed out."""
    from selenium.common.exceptions import TimeoutException
    try:
        return WebDriverWait(driver, timeout).until(condition)
    except TimeoutException:
        heading = driver.execute_script("var h=document.querySelector('main h1, h1'); return h ? h.textContent.trim() : ''")
        raise AssertionError(f"timed out waiting for {what}; url={driver.current_url!r} heading={heading!r}") from None


def login_as(driver, role):
    driver.delete_all_cookies()
    perform_login(driver, TEST_USERS[role]["email"], TEST_USERS[role]["password"])


def submit_achievement(driver, title, certificate_path=None, description="Workflow test"):
    """Fill and submit the student's Add Achievement form (a certificate is required by the form)."""
    if certificate_path is None:
        import tempfile
        certificate_path = os.path.join(tempfile.gettempdir(), f"{RUN}-certificate.pdf")
        with open(certificate_path, "wb") as f:
            f.write(PDF_BYTES)
    wait = WebDriverWait(driver, 10)
    driver.get(f"{BASE_URL}/achievements?action=add")
    wait_for(driver, EC.visibility_of_element_located((By.ID, "title")), "the Add Achievement form").send_keys(title)
    Select(driver.find_element(By.ID, "categoryId")).select_by_value(CATEGORY_ID)
    # Date inputs are locale-dependent with send_keys; set the ISO value directly
    driver.execute_script("arguments[0].value = '2026-11-20';", driver.find_element(By.ID, "date"))
    driver.find_element(By.ID, "description").send_keys(description)
    driver.find_element(By.ID, "certificateFile").send_keys(str(certificate_path))
    btn = driver.find_element(By.XPATH, "//button[@type='submit' and contains(., 'Save Achievement')]")
    driver.execute_script("arguments[0].scrollIntoView({block:'center'});", btn)
    btn.click()
    wait_for(driver, lambda d: "action=add" not in d.current_url, "the achievement to save")


def row_for(driver, text):
    """The <tr> on the current page whose text contains `text`."""
    rows = driver.find_elements(By.XPATH, f"//tr[contains(normalize-space(.), {xpath_literal(text)})]")
    return rows[0] if rows else None


def xpath_literal(s):
    if "'" not in s:
        return f"'{s}'"
    return "concat('" + s.replace("'", "', \"'\", '") + "')"


def student_status(driver, title):
    driver.get(f"{BASE_URL}/achievements")
    WebDriverWait(driver, 10).until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
    row = row_for(driver, title)
    assert row is not None, f"'{title}' not in the student's achievement list"
    # textContent, not .text: .text is empty while the page's fade-in animation runs
    return " ".join(row.get_attribute("textContent").split())


def click_in_row(driver, title, button_xpath, url):
    driver.get(url)
    WebDriverWait(driver, 10).until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
    row = row_for(driver, title)
    assert row is not None, f"'{title}' not listed at {url}"
    btn = row.find_element(By.XPATH, button_xpath)
    driver.execute_script("arguments[0].scrollIntoView({block:'center'});", btn)
    btn.click()
    WebDriverWait(driver, 10).until(lambda d: "success=1" in d.current_url or "error" in d.current_url)
    assert "success=1" in driver.current_url, f"action failed: {driver.current_url}"


def teacher_action(driver, title, action):
    label = "Forward" if action == "forward" else "Reject"
    click_in_row(driver, title, f".//button[@type='submit' and contains(., '{label}')]", f"{BASE_URL}/admin/achievements")


def admin_approve(driver, title, points=None):
    wait = WebDriverWait(driver, 10)
    driver.get(f"{BASE_URL}/admin/achievements")
    wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
    row = row_for(driver, title)
    assert row is not None, f"'{title}' not in the admin's forwarded list"
    opener = row.find_element(By.XPATH, ".//button[@data-bs-toggle='modal']")
    driver.execute_script("arguments[0].scrollIntoView({block:'center'});", opener)
    opener.click()
    modal = wait_for(driver, EC.visibility_of_element_located((By.CSS_SELECTOR, opener.get_attribute("data-bs-target"))),
                     "the approve dialog")
    pts = modal.find_element(By.NAME, "assignedPoints")
    suggested = pts.get_attribute("value")
    if points is not None:
        pts.clear()
        pts.send_keys(str(points))
    confirm = modal.find_element(By.XPATH, ".//button[@type='submit' and contains(., 'Confirm Approval')]")
    # wait for Bootstrap's fade-in to finish before clicking
    dialog = modal.find_element(By.CSS_SELECTOR, ".modal-dialog")
    wait.until(lambda d: d.execute_script(
        "return getComputedStyle(arguments[0]).opacity === '1' && getComputedStyle(arguments[1]).transform === 'none'",
        modal, dialog))
    assert confirm.is_displayed(), "Confirm Approval button not visible"
    # Selenium mis-computes click coordinates inside Bootstrap's scrollable modal, so submit
    # the way a keyboard user would: Enter in the points field submits the modal's form.
    pts.send_keys(Keys.ENTER)
    wait.until(lambda d: "success=1" in d.current_url or "error" in d.current_url)
    assert "success=1" in driver.current_url, f"approve failed: {driver.current_url}"
    return suggested


def admin_reject(driver, title):
    click_in_row(driver, title, ".//button[@type='submit' and contains(., 'Reject')]", f"{BASE_URL}/admin/achievements")


def dashboard_points(driver):
    driver.get(f"{BASE_URL}/dashboard")
    el = WebDriverWait(driver, 10).until(EC.presence_of_element_located(
        (By.XPATH, "//h6[contains(., 'Activity Points')]/ancestor::div[contains(@class,'card')][1]//h3")))
    value = re.sub(r"\D", "", el.get_attribute("textContent"))
    assert value, "Activity Points value not found on dashboard"
    return int(value)


# ── Workflow tests ──────────────────────────────────────────────────────────

class TestApprovalWorkflow:
    """The happy path through all three roles, with a certificate upload."""

    def test_full_lifecycle_submit_forward_approve(self, driver, workflow_env, tmp_path):
        title = f"{RUN} Hackathon winner"
        cert = tmp_path / "certificate.pdf"
        cert.write_bytes(PDF_BYTES)

        # 1. Student submits with a certificate -> Pending
        login_as(driver, "student")
        points_before = dashboard_points(driver)
        submit_achievement(driver, title, cert)
        assert "Pending" in student_status(driver, title)

        # 2. Teacher sees it in the review queue and forwards it
        login_as(driver, "teacher")
        teacher_action(driver, title, "forward")
        driver.get(f"{BASE_URL}/admin/achievements")
        assert row_for(driver, title) is None, "forwarded item still in the teacher's pending queue"

        # 3. Student now sees Forwarded
        login_as(driver, "student")
        assert "Forwarded" in student_status(driver, title)

        # 4. Admin sees it with its certificate, and the certificate opens with the right bytes
        login_as(driver, "academic_admin")
        driver.get(f"{BASE_URL}/admin/achievements")
        row = row_for(driver, title)
        assert row is not None, "forwarded achievement missing from admin queue"
        link = row.find_element(By.XPATH, ".//a[contains(@href, 'mode=download')]").get_attribute("href")
        s = requests.Session()
        for c in driver.get_cookies():
            s.cookies.set(c["name"], c["value"])
        dl = s.get(link, timeout=15)
        assert dl.status_code == 200 and dl.content == PDF_BYTES, "certificate download does not match the upload"

        # 5. Admin approves; the point rule pre-fills the suggested points
        suggested = admin_approve(driver, title)
        assert suggested == str(workflow_env["points"]), f"suggested points {suggested} != rule {workflow_env['points']}"

        # 6. Student sees Approved, the points on the row, and the dashboard total goes up
        login_as(driver, "student")
        status = student_status(driver, title)
        assert "Approved" in status and f"+{workflow_env['points']} pts" in status, status
        assert dashboard_points(driver) == points_before + workflow_env["points"]

    def test_admin_can_override_suggested_points(self, driver, workflow_env):
        title = f"{RUN} Override points"
        login_as(driver, "student")
        submit_achievement(driver, title)
        login_as(driver, "teacher")
        teacher_action(driver, title, "forward")
        login_as(driver, "academic_admin")
        admin_approve(driver, title, points=7)
        login_as(driver, "student")
        assert "+7 pts" in student_status(driver, title)


class TestRejectionWorkflows:

    def test_teacher_rejects(self, driver, workflow_env):
        title = f"{RUN} Teacher rejects"
        login_as(driver, "student")
        submit_achievement(driver, title)
        login_as(driver, "teacher")
        teacher_action(driver, title, "reject")
        login_as(driver, "academic_admin")
        driver.get(f"{BASE_URL}/admin/achievements")
        assert row_for(driver, title) is None, "teacher-rejected item reached the admin"
        login_as(driver, "student")
        assert "Rejected" in student_status(driver, title)

    def test_admin_rejects_forwarded(self, driver, workflow_env):
        title = f"{RUN} Admin rejects"
        login_as(driver, "student")
        submit_achievement(driver, title)
        login_as(driver, "teacher")
        teacher_action(driver, title, "forward")
        login_as(driver, "academic_admin")
        admin_reject(driver, title)
        login_as(driver, "student")
        status = student_status(driver, title)
        assert "Rejected" in status and "pts" not in status


class TestWorkflowSecurity:

    def test_student_cannot_forward_or_approve(self, driver, workflow_env):
        title = f"{RUN} Self approve"
        login_as(driver, "student")
        submit_achievement(driver, title)
        s = _requests_session("student")
        tok = _token(s)
        conn = _db(); cur = conn.cursor()
        cur.execute("SELECT id FROM achievements WHERE user_id=%s AND title=%s", (workflow_env["student_id"], title))
        aid = cur.fetchone()[0]; conn.close()
        for action in ("forward", "approve"):
            r = s.post(f"{BASE_URL}/admin/achievements",
                       data={"csrf_token": tok, "action": action, "id": aid, "assignedPoints": "999"}, timeout=15)
            assert r.status_code in (403, 200, 302)
        assert "Pending" in student_status(driver, title), "student changed their own achievement's status"

    def _achievement_id(self, workflow_env, title):
        conn = _db(); cur = conn.cursor()
        cur.execute("SELECT id FROM achievements WHERE user_id=%s AND title=%s", (workflow_env["student_id"], title))
        aid = cur.fetchone()[0]; conn.close()
        return aid

    def test_admin_cannot_approve_unforwarded(self, driver, workflow_env):
        """Regression: an admin must not approve an item that skipped teacher review."""
        title = f"{RUN} Skip teacher"
        login_as(driver, "student")
        submit_achievement(driver, title)
        aid = self._achievement_id(workflow_env, title)
        s = _requests_session("academic_admin")
        r = s.post(f"{BASE_URL}/admin/achievements",
                   data={"csrf_token": _token(s), "action": "approve", "id": aid, "assignedPoints": "50"},
                   allow_redirects=False, timeout=15)
        assert "error=invalid_status" in r.headers.get("Location", ""), r.headers.get("Location")
        assert "Pending" in student_status(driver, title), "admin approved an achievement that skipped teacher review"

    def test_teacher_cannot_reprocess_rejected(self, driver, workflow_env):
        """Regression: once rejected, a teacher cannot forward the item to the admin."""
        title = f"{RUN} Re-forward rejected"
        login_as(driver, "student")
        submit_achievement(driver, title)
        login_as(driver, "teacher")
        teacher_action(driver, title, "reject")
        aid = self._achievement_id(workflow_env, title)
        s = _requests_session("teacher")
        r = s.post(f"{BASE_URL}/admin/achievements",
                   data={"csrf_token": _token(s), "action": "forward", "id": aid}, allow_redirects=False, timeout=15)
        assert "error=invalid_status" in r.headers.get("Location", ""), r.headers.get("Location")
        # the user-facing message explains why nothing changed
        driver.get(urljoin(BASE_URL + "/", r.headers["Location"]))
        assert "no longer awaiting your review" in driver.page_source
        login_as(driver, "student")
        assert "Rejected" in student_status(driver, title)

    def test_user_text_is_escaped_for_teacher_and_admin(self, driver, workflow_env):
        """Regression for stored XSS: HTML in a student's title/description must be shown as text."""
        title = f'{RUN} <img src=x onerror="window.__xss=1">'
        description = '<img src=y onerror="window.__xss=2">'
        login_as(driver, "student")
        submit_achievement(driver, title, description=description)
        def assert_no_script_ran(who):
            driver.get(f"{BASE_URL}/admin/achievements")
            WebDriverWait(driver, 10).until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
            time.sleep(1)
            assert driver.execute_script("return window.__xss") is None, f"script from student input ran for the {who}"
            assert row_for(driver, title) is not None, f"title not displayed as plain text for the {who}"

        login_as(driver, "teacher")
        assert_no_script_ran("teacher")
        teacher_action(driver, title, "forward")
        login_as(driver, "academic_admin")
        assert_no_script_ran("admin")
