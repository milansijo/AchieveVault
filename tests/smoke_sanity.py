"""
AchieveVault: smoke and sanity checks over HTTP (no browser).

  py -3.10 tests/smoke_sanity.py smoke    # is the build alive? every role can log in and reach its landing page
  py -3.10 tests/smoke_sanity.py sanity   # focused checks on the areas changed in the working tree

Requires the app on http://localhost:8080/AchievementTracker and the seeded
selenium_* users (tests/seed_test_data.py).
"""
import re
import sys
import requests

BASE = "http://localhost:8080/AchievementTracker"
PW = "Test@1234"
USERS = {
    "user": "selenium_student@test.com",
    "teacher": "selenium_teacher@test.com",
    "academic_admin": "selenium_admin@test.com",
    "super_admin": "selenium_superadmin@test.com",
}
LANDING = {
    "user": ["/dashboard", "/achievements", "/goals", "/analytics", "/categories", "/profile"],
    "teacher": ["/dashboard", "/teacher/students", "/teacher/groups", "/profile"],
    "academic_admin": ["/dashboard", "/admin/achievements", "/admin/students", "/admin/teachers", "/admin/groups",
                       "/admin/categories", "/admin/point-rules", "/admin/audit-log", "/admin/bulk-import",
                       "/admin/departments", "/admin/courses"],
    "super_admin": ["/superadmin/dashboard", "/superadmin/users", "/superadmin/institutions", "/superadmin/departments"],
}
ERROR_MARKERS = re.compile(r"(HTTP Status 500|Exception|Stacktrace|jakarta\.servlet\.ServletException|org\.apache\.jasper)", re.I)

results = []


def check(name, cond, detail=""):
    results.append((name, bool(cond), detail))
    print(f"  {'PASS' if cond else 'FAIL'}  {name}" + (f"\n        {detail}" if not cond and detail else ""))


def login(role):
    s = requests.Session()
    s.get(f"{BASE}/login.jsp", timeout=10)
    r = s.post(f"{BASE}/LoginServlet", data={"email": USERS[role], "password": PW}, allow_redirects=False, timeout=15)
    return s, r


def csrf_token(s, path):
    html = s.get(BASE + path, timeout=10).text
    m = re.search(r'name="csrf_token"\s+value="([^"]+)"', html)
    return m.group(1) if m else None


def page_ok(s, path):
    r = s.get(BASE + path, allow_redirects=False, timeout=15)
    bad = ERROR_MARKERS.search(r.text or "")
    return r, (r.status_code == 200 and not bad), f"status={r.status_code} loc={r.headers.get('Location')} marker={bad.group(0) if bad else None}"


def smoke():
    print("\n== SMOKE ==")
    r = requests.get(f"{BASE}/login.jsp", timeout=10)
    check("login page loads (200)", r.status_code == 200 and "LoginServlet" in r.text, f"status={r.status_code}")
    # (self-registration is disabled by design, so register.jsp is not checked)
    for p in ["/forgot-password", "/css/style.css"]:
        r = requests.get(BASE + p, timeout=10)
        check(f"public resource {p} loads", r.status_code == 200, f"status={r.status_code}")
    for role in USERS:
        s, r = login(role)
        loc = r.headers.get("Location", "")
        check(f"[{role}] login redirects away from login page", r.status_code == 302 and "login.jsp" not in loc, f"status={r.status_code} loc={loc}")
        first = LANDING[role][0]
        _, ok, det = page_ok(s, first)
        check(f"[{role}] landing page {first} renders", ok, det)


def sanity():
    print("\n== SANITY ==")
    # Login (LoginServlet.java, login.jsp changed)
    s = requests.Session()
    r = s.post(f"{BASE}/LoginServlet", data={"email": USERS["user"], "password": "wrong"}, allow_redirects=False)
    check("bad password -> back to login with error", "login.jsp?error" in r.headers.get("Location", ""), r.headers.get("Location"))
    r = s.post(f"{BASE}/LoginServlet", data={"email": "' OR 1=1 -- ", "password": "x"}, allow_redirects=False)
    check("SQL-injection style email rejected", "error" in r.headers.get("Location", ""), r.headers.get("Location"))

    # Security headers (SecurityHeadersFilter.java changed)
    r = requests.get(f"{BASE}/login.jsp")
    check("security headers present", all(h in r.headers for h in ["X-Frame-Options", "X-Content-Type-Options", "Content-Security-Policy"]))
    check("no HSTS over plain HTTP", "Strict-Transport-Security" not in r.headers)

    # Auth guards
    anon = requests.Session()
    for p in ["/dashboard", "/achievements", "/admin/achievements", "/superadmin/users", "/files/certificate?id=x", "/export/group"]:
        r = anon.get(BASE + p, allow_redirects=False)
        check(f"anonymous {p} -> redirected to login", r.status_code in (302, 401, 403) and r.status_code != 200, f"status={r.status_code} loc={r.headers.get('Location')}")

    st, _ = login("user")
    for p in ["/admin/achievements", "/superadmin/users", "/teacher/students", "/admin/bulk-import"]:
        r = st.get(BASE + p, allow_redirects=False)
        check(f"student blocked from {p}", r.status_code != 200, f"status={r.status_code}")

    # CSRF (CsrfFilter.java changed)
    r = st.post(f"{BASE}/goals", data={"action": "add", "title": "csrf-probe"}, allow_redirects=False)
    check("urlencoded POST without csrf_token -> 403", r.status_code == 403, f"status={r.status_code}")
    tok = csrf_token(st, "/goals?action=add")
    check("csrf_token rendered into forms", bool(tok))

    # Forged multipart POST with no token, parameters smuggled in the query string.
    # Must not create a goal (CsrfFilter used to skip all multipart requests).
    add_html = st.get(f"{BASE}/goals?action=add").text
    cat = re.search(r'<option value="([^"]+)"', add_html)
    forged = "csrf_forged_" + str(id(st))
    qs = {"action": "insert", "name": forged, "targetMilestone": "x",
          "categoryId": cat.group(1) if cat else "", "targetDate": "2027-01-01"}
    r = st.post(f"{BASE}/goals", params=qs, files={"dummy": ("a.txt", b"x")}, allow_redirects=False)
    goals_html = st.get(f"{BASE}/goals").text
    created = forged in goals_html
    check("forged multipart POST without csrf_token is blocked", not created and r.status_code == 403,
          f"status={r.status_code} goal_created={created}")
    if created:  # clean up the forged goal using a legitimate, token-bearing delete
        m = re.search(re.escape(forged) + r'.*?name="id" value="([^"]+)"', goals_html, re.S)
        if m:
            st.post(f"{BASE}/goals", data={"action": "delete", "id": m.group(1),
                                           "csrf_token": csrf_token(st, "/goals")})
    # Legitimate multipart upload with the token must still be accepted by the filter
    r = st.post(f"{BASE}/achievements", data={"csrf_token": tok,
                                             "action": "noop"}, files={"dummy": ("a.txt", b"x")}, allow_redirects=False)
    check("multipart POST with valid csrf_token passes the filter", r.status_code != 403, f"status={r.status_code}")

    # Every role's pages render without server errors (the many changed JSPs/servlets)
    for role, pages in LANDING.items():
        s, _ = login(role)
        for p in pages:
            _, ok, det = page_ok(s, p)
            check(f"[{role}] {p} renders without error", ok, det)

    # Logout invalidates session
    s, _ = login("user")
    s.get(f"{BASE}/logout")
    r = s.get(f"{BASE}/dashboard", allow_redirects=False)
    check("after logout /dashboard requires login", r.status_code == 302 and "Login" in r.headers.get("Location", "") or "login" in r.headers.get("Location", ""), f"status={r.status_code}")


if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else "smoke"
    {"smoke": smoke, "sanity": sanity}[mode]()
    failed = [r for r in results if not r[1]]
    print(f"\nRESULT ({mode}): {len(results) - len(failed)} passed, {len(failed)} failed")
    sys.exit(1 if failed else 0)
