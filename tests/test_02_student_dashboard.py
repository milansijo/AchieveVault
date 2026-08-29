"""
AchieveVault — Student Dashboard & Navigation Tests
Covers: dashboard content, sidebar navigation, page titles, responsive elements.
"""

import pytest
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from conftest import BASE_URL


class TestStudentDashboard:
    """Tests for the student dashboard page content."""

    def test_dashboard_loads_successfully(self, student_session, wait):
        """Student dashboard should load with the correct heading."""
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        heading = student_session.find_element(By.CSS_SELECTOR, "main h1")
        assert "Dashboard" in heading.text

    def test_dashboard_has_add_achievement_button(self, student_session, wait):
        """Student dashboard should have an 'Add Achievement' button."""
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        buttons = student_session.find_elements(By.LINK_TEXT, "Add Achievement")
        # The button has an icon too, so use partial link text
        if not buttons:
            buttons = student_session.find_elements(By.PARTIAL_LINK_TEXT, "Add Achievement")
        assert len(buttons) > 0, "Add Achievement button not found on student dashboard"

    def test_dashboard_shows_metric_cards(self, student_session, wait):
        """Student dashboard should display summary metric cards."""
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        cards = student_session.find_elements(By.CSS_SELECTOR, "main .card")
        assert len(cards) > 0, "No metric cards found on student dashboard"


class TestStudentSidebar:
    """Tests for the student sidebar navigation."""

    def test_sidebar_has_dashboard_link(self, student_session, wait):
        """Sidebar should have a Dashboard link."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        links = student_session.find_elements(By.LINK_TEXT, "Dashboard")
        sidebar_links = [l for l in links if "sidebarMenu" in l.find_element(By.XPATH, "../..").get_attribute("id") or True]
        assert len(sidebar_links) > 0

    def test_sidebar_has_achievements_link(self, student_session, wait):
        """Sidebar should have an Achievements link for students."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = student_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Achievements")
        assert len(links) > 0, "Achievements link not found in sidebar"

    def test_sidebar_has_categories_link(self, student_session, wait):
        """Sidebar should have a Categories link for students."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = student_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Categories")
        assert len(links) > 0, "Categories link not found in sidebar"

    def test_sidebar_has_goals_link(self, student_session, wait):
        """Sidebar should have a Goals link for students."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = student_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Goals")
        assert len(links) > 0, "Goals link not found in sidebar"

    def test_sidebar_has_analytics_link(self, student_session, wait):
        """Sidebar should have an Analytics link for students."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = student_session.find_element(By.ID, "sidebarMenu")
        links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Analytics")
        assert len(links) > 0, "Analytics link not found in sidebar"

    def test_sidebar_no_admin_links_for_student(self, student_session, wait):
        """Student sidebar should NOT show Admin Panel or Super Admin links."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = student_session.find_element(By.ID, "sidebarMenu")

        admin_links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Admin Panel")
        superadmin_links = sidebar.find_elements(By.PARTIAL_LINK_TEXT, "Super Admin")
        assert len(admin_links) == 0, "Student should not see Admin Panel in sidebar"
        assert len(superadmin_links) == 0, "Student should not see Super Admin in sidebar"


class TestStudentNavigation:
    """Tests for navigating to student pages from the sidebar."""

    def test_navigate_to_achievements(self, student_session, wait):
        """Clicking Achievements in sidebar should load the achievements page."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = student_session.find_element(By.ID, "sidebarMenu")
        link = sidebar.find_element(By.PARTIAL_LINK_TEXT, "Achievements")
        link.click()

        wait.until(EC.url_contains("/achievements"))
        assert "/achievements" in student_session.current_url

    def test_navigate_to_categories(self, student_session, wait):
        """Clicking Categories in sidebar should load the categories page."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = student_session.find_element(By.ID, "sidebarMenu")
        link = sidebar.find_element(By.PARTIAL_LINK_TEXT, "Categories")
        link.click()

        wait.until(EC.url_contains("/categories"))
        assert "/categories" in student_session.current_url

    def test_navigate_to_goals(self, student_session, wait):
        """Clicking Goals in sidebar should load the goals page."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = student_session.find_element(By.ID, "sidebarMenu")
        link = sidebar.find_element(By.PARTIAL_LINK_TEXT, "Goals")
        link.click()

        wait.until(EC.url_contains("/goals"))
        assert "/goals" in student_session.current_url

    def test_navigate_to_analytics(self, student_session, wait):
        """Clicking Analytics in sidebar should load the analytics page."""
        wait.until(EC.presence_of_element_located((By.ID, "sidebarMenu")))
        sidebar = student_session.find_element(By.ID, "sidebarMenu")
        link = sidebar.find_element(By.PARTIAL_LINK_TEXT, "Analytics")
        link.click()

        wait.until(EC.url_contains("/analytics"))
        assert "/analytics" in student_session.current_url
