"""
AchieveVault — Academic Admin Dashboard & Workflow Tests
Covers: admin dashboard, admin sidebar, student/teacher management pages,
        groups, point rules, courses, departments, categories, audit log, bulk import.
"""

import pytest
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from conftest import BASE_URL


class TestAdminDashboard:
    """Tests for the Academic Admin dashboard."""

    def test_admin_dashboard_loads(self, admin_session, wait):
        """Admin dashboard should load with the correct heading."""
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        heading = admin_session.find_element(By.CSS_SELECTOR, "main h1")
        assert "Admin" in heading.text or "Dashboard" in heading.text

    def test_admin_dashboard_shows_cards(self, admin_session, wait):
        """Admin dashboard should display summary cards."""
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        cards = admin_session.find_elements(By.CSS_SELECTOR, "main .card")
        assert len(cards) > 0, "No cards found on admin dashboard"


class TestAdminSidebar:
    """Tests for the Academic Admin sidebar navigation."""

    def test_sidebar_has_admin_panel(self, admin_session, wait):
        """Admin sidebar should have an Admin Panel link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = admin_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Admin Panel")
        assert len(links) > 0

    def test_sidebar_has_student_groups(self, admin_session, wait):
        """Admin sidebar should have a Student Groups link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = admin_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Student Groups")
        assert len(links) > 0

    def test_sidebar_has_teachers(self, admin_session, wait):
        """Admin sidebar should have a Teachers link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = admin_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Teachers")
        assert len(links) > 0

    def test_sidebar_has_students(self, admin_session, wait):
        """Admin sidebar should have a Students link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = admin_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Students")
        assert len(links) > 0

    def test_sidebar_has_bulk_import(self, admin_session, wait):
        """Admin sidebar should have a Bulk Import link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = admin_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Bulk Import")
        assert len(links) > 0

    def test_sidebar_has_point_rules(self, admin_session, wait):
        """Admin sidebar should have a Point Rules link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = admin_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Point Rules")
        assert len(links) > 0

    def test_sidebar_has_courses(self, admin_session, wait):
        """Admin sidebar should have a Courses link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = admin_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Courses")
        assert len(links) > 0

    def test_sidebar_has_departments(self, admin_session, wait):
        """Admin sidebar should have a Departments link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = admin_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Departments")
        assert len(links) > 0

    def test_sidebar_has_categories(self, admin_session, wait):
        """Admin sidebar should have a Categories link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = admin_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Categories")
        assert len(links) > 0

    def test_sidebar_has_audit_log(self, admin_session, wait):
        """Admin sidebar should have an Audit Log link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = admin_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Audit Log")
        assert len(links) > 0


class TestAdminPages:
    """Tests for all Academic Admin management pages loading successfully."""

    def test_admin_achievements_page(self, admin_session, wait):
        """Admin achievements review page should load."""
        admin_session.get(f"{BASE_URL}/admin/achievements")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        assert "login" not in admin_session.current_url.lower()

    def test_admin_groups_page(self, admin_session, wait):
        """Admin groups management page should load."""
        admin_session.get(f"{BASE_URL}/admin/groups")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        assert "Group" in admin_session.page_source

    def test_admin_teachers_page(self, admin_session, wait):
        """Admin teachers management page should load."""
        admin_session.get(f"{BASE_URL}/admin/teachers")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        assert "Teacher" in admin_session.page_source

    def test_admin_students_page(self, admin_session, wait):
        """Admin students management page should load."""
        admin_session.get(f"{BASE_URL}/admin/students")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        assert "Student" in admin_session.page_source

    def test_admin_bulk_import_page(self, admin_session, wait):
        """Admin bulk import page should load."""
        admin_session.get(f"{BASE_URL}/admin/bulk-import")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        assert "Import" in admin_session.page_source or "Bulk" in admin_session.page_source

    def test_admin_point_rules_page(self, admin_session, wait):
        """Admin point rules page should load."""
        admin_session.get(f"{BASE_URL}/admin/point-rules")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        assert "Point" in admin_session.page_source or "Rule" in admin_session.page_source

    def test_admin_courses_page(self, admin_session, wait):
        """Admin courses page should load."""
        admin_session.get(f"{BASE_URL}/admin/courses")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        assert "Course" in admin_session.page_source

    def test_admin_departments_page(self, admin_session, wait):
        """Admin departments page should load."""
        admin_session.get(f"{BASE_URL}/admin/departments")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        assert "Department" in admin_session.page_source

    def test_admin_categories_page(self, admin_session, wait):
        """Admin categories management page should load."""
        admin_session.get(f"{BASE_URL}/admin/categories")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        assert "Categor" in admin_session.page_source

    def test_admin_audit_log_page(self, admin_session, wait):
        """Admin audit log page should load."""
        admin_session.get(f"{BASE_URL}/admin/audit-log")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        assert "Audit" in admin_session.page_source or "Log" in admin_session.page_source
