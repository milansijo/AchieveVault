"""
AchieveVault — Teacher Dashboard & Workflow Tests
Covers: teacher dashboard, assigned groups, student list, admin panel access.
"""

import pytest
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from conftest import BASE_URL


class TestTeacherDashboard:
    """Tests for the teacher dashboard view."""

    def test_teacher_dashboard_loads(self, teacher_session, wait):
        """Teacher dashboard should load with 'Teacher Dashboard' heading."""
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        heading = teacher_session.find_element(By.CSS_SELECTOR, "main h1")
        assert "Teacher" in heading.text or "Dashboard" in heading.text

    def test_teacher_dashboard_shows_metric_cards(self, teacher_session, wait):
        """Teacher dashboard should display metric cards (groups, students, etc.)."""
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        cards = teacher_session.find_elements(By.CSS_SELECTOR, "main .card")
        assert len(cards) > 0, "No metric cards found on teacher dashboard"

    def test_teacher_no_add_achievement_button(self, teacher_session, wait):
        """Teacher dashboard should NOT have an 'Add Achievement' button."""
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        add_btns = teacher_session.find_elements(By.PARTIAL_LINK_TEXT, "Add Achievement")
        assert len(add_btns) == 0, "Teacher should not see Add Achievement button"


class TestTeacherSidebar:
    """Tests for the teacher sidebar navigation."""

    def test_sidebar_has_dashboard_link(self, teacher_session, wait):
        """Teacher sidebar should have a Dashboard link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = teacher_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Dashboard")
        assert len(links) > 0

    def test_sidebar_has_admin_panel_link(self, teacher_session, wait):
        """Teacher sidebar should have an Admin Panel link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = teacher_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Admin Panel")
        assert len(links) > 0, "Admin Panel link not found for teacher"

    def test_sidebar_has_student_groups_link(self, teacher_session, wait):
        """Teacher sidebar should have a Student Groups link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = teacher_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Student Groups")
        assert len(links) > 0, "Student Groups link not found for teacher"

    def test_sidebar_has_my_students_link(self, teacher_session, wait):
        """Teacher sidebar should have a My Students link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = teacher_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "My Students")
        assert len(links) > 0, "My Students link not found for teacher"

    def test_sidebar_no_superadmin_links(self, teacher_session, wait):
        """Teacher sidebar should NOT show Super Admin links."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = teacher_session.find_element(By.ID, "sidebarMenu")
        sa_links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "User Management")
        assert len(sa_links) == 0, "Teacher should not see Super Admin links"


class TestTeacherPages:
    """Tests for teacher-specific pages."""

    def test_teacher_groups_page_loads(self, teacher_session, wait):
        """Teacher groups page should load successfully."""
        teacher_session.get(f"{BASE_URL}/teacher/groups")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        page_source = teacher_session.page_source
        assert "Group" in page_source

    def test_teacher_students_page_loads(self, teacher_session, wait):
        """Teacher students page should load successfully."""
        teacher_session.get(f"{BASE_URL}/teacher/students")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        page_source = teacher_session.page_source
        assert "Student" in page_source

    def test_teacher_admin_panel_loads(self, teacher_session, wait):
        """Teacher admin panel (review achievements) should load."""
        teacher_session.get(f"{BASE_URL}/admin/achievements")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        # Should not be redirected to login
        assert "login" not in teacher_session.current_url.lower()
