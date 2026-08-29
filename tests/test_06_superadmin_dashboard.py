"""
AchieveVault — Super Admin Dashboard & Management Tests
Covers: super admin dashboard, sidebar links, user management,
        institutions page, and super admin specific routes.
"""

import pytest
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from conftest import BASE_URL


class TestSuperAdminDashboard:
    """Tests for the Super Admin dashboard."""

    def test_superadmin_dashboard_loads(self, superadmin_session, wait):
        """Super Admin dashboard should load with correct heading."""
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        heading = superadmin_session.find_element(By.CSS_SELECTOR, "main h1")
        assert "Super Admin" in heading.text or "Dashboard" in heading.text

    def test_superadmin_dashboard_has_metric_cards(self, superadmin_session, wait):
        """Super Admin dashboard should show platform-wide metric cards."""
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        cards = superadmin_session.find_elements(By.CSS_SELECTOR, "main .card")
        assert len(cards) >= 4, "Expected at least 4 metric cards (institutions, students, teachers, groups)"

    def test_superadmin_dashboard_shows_institution_count(self, superadmin_session, wait):
        """Super Admin dashboard should display the institution count."""
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        page_text = superadmin_session.page_source
        assert "Institution" in page_text

    def test_superadmin_dashboard_shows_student_count(self, superadmin_session, wait):
        """Super Admin dashboard should display total student count."""
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        page_text = superadmin_session.page_source
        assert "Student" in page_text


class TestSuperAdminSidebar:
    """Tests for the Super Admin sidebar navigation."""

    def test_sidebar_has_dashboard_link(self, superadmin_session, wait):
        """Super Admin sidebar should have a Dashboard link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = superadmin_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Dashboard")
        assert len(links) > 0

    def test_sidebar_has_user_management_link(self, superadmin_session, wait):
        """Super Admin sidebar should have a User Management link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = superadmin_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "User Management")
        assert len(links) > 0, "User Management link not found for Super Admin"

    def test_sidebar_has_institutions_link(self, superadmin_session, wait):
        """Super Admin sidebar should have an Institutions link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = superadmin_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Institutions")
        assert len(links) > 0, "Institutions link not found for Super Admin"

    def test_sidebar_no_student_links(self, superadmin_session, wait):
        """Super Admin sidebar should NOT show student-specific links (Achievements, Goals)."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = superadmin_session.find_element(By.ID, "sidebarMenu")

        achievement_links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Achievements")
        goal_links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Goals")
        assert len(achievement_links) == 0, "Super Admin should not see Achievements link"
        assert len(goal_links) == 0, "Super Admin should not see Goals link"


class TestSuperAdminPages:
    """Tests for Super Admin management pages loading successfully."""

    def test_user_management_page_loads(self, superadmin_session, wait):
        """User management page should load for Super Admin."""
        superadmin_session.get(f"{BASE_URL}/superadmin/users")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        assert "login" not in superadmin_session.current_url.lower()
        assert "User" in superadmin_session.page_source

    def test_institutions_page_loads(self, superadmin_session, wait):
        """Institutions page should load for Super Admin."""
        superadmin_session.get(f"{BASE_URL}/superadmin/institutions")
        wait.until(EC.presence_of_element_located((By.ID, "page-content-wrapper")))
        assert "login" not in superadmin_session.current_url.lower()
        assert "Institution" in superadmin_session.page_source

    def test_user_management_has_tabs(self, superadmin_session, wait):
        """User management page should have tabs for different user types."""
        superadmin_session.get(f"{BASE_URL}/superadmin/users")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        page_source = superadmin_session.page_source
        # Should have Teacher and Admin tabs/sections
        assert "Teacher" in page_source or "Admin" in page_source

    def test_superadmin_dashboard_navigation(self, superadmin_session, wait):
        """Clicking Dashboard in sidebar should navigate to super admin dashboard."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = superadmin_session.find_element(By.ID, "sidebarMenu")
        link = sidebar.find_element(By.PARTIAL_LINK_TEXT, "Dashboard")
        link.click()

        wait.until(EC.url_contains("/superadmin/dashboard"))
        assert "/superadmin/dashboard" in superadmin_session.current_url
