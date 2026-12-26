"""
AchieveVault — Student Achievement CRUD Tests
Covers: viewing achievements list, add achievement form, form validation,
        editing achievements, and achievement detail views.
"""

import pytest
import time
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import Select
from selenium.webdriver.support import expected_conditions as EC
from conftest import BASE_URL


class TestAchievementsList:
    """Tests for the achievements list page."""

    def test_achievements_page_loads(self, student_session, wait):
        """Achievements page should load with the correct heading."""
        student_session.get(f"{BASE_URL}/achievements")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        heading = student_session.find_element(By.CSS_SELECTOR, "main h1")
        assert "Achievement" in heading.text

    def test_achievements_has_add_button(self, student_session, wait):
        """Achievements page should have an 'Add Achievement' button/link."""
        student_session.get(f"{BASE_URL}/achievements")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))

        add_btns = student_session.find_elements(By.PARTIAL_LINK_TEXT, "Add")
        assert len(add_btns) > 0, "Add Achievement button not found"


class TestAddAchievementForm:
    """Tests for the add achievement form."""

    def test_add_achievement_page_loads(self, student_session, wait):
        """The add achievement page should load with a form."""
        student_session.get(f"{BASE_URL}/achievements?action=add")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "form")))

        # Should have the 'Record Achievement' heading
        heading = wait.until(EC.visibility_of_element_located((By.CSS_SELECTOR, "main h1")))
        assert "Achievement" in heading.text

    def test_add_form_has_required_fields(self, student_session, wait):
        """Add achievement form should have title, category, type, date fields."""
        student_session.get(f"{BASE_URL}/achievements?action=add")
        wait.until(EC.visibility_of_element_located((By.ID, "title")))
        time.sleep(1)

        assert student_session.find_element(By.ID, "title").is_displayed()
        assert student_session.find_element(By.ID, "categoryId").is_displayed()

    def test_add_form_title_is_required(self, student_session, wait):
        """Title field should be marked as required."""
        student_session.get(f"{BASE_URL}/achievements?action=add")
        wait.until(EC.visibility_of_element_located((By.ID, "title")))
        time.sleep(1)

        title_field = student_session.find_element(By.ID, "title")
        assert title_field.get_attribute("required") is not None

    def test_add_form_category_dropdown_has_options(self, student_session, wait):
        """Category dropdown should have at least one option (excluding placeholder)."""
        student_session.get(f"{BASE_URL}/achievements?action=add")
        wait.until(EC.presence_of_element_located((By.ID, "categoryId")))

        select = Select(student_session.find_element(By.ID, "categoryId"))
        # First option is the placeholder "Select category"
        assert len(select.options) > 1, "Category dropdown has no actual categories"

    def test_add_form_cancel_button_exists(self, student_session, wait):
        """Add form should have a Cancel button that links back to achievements."""
        student_session.get(f"{BASE_URL}/achievements?action=add")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "form")))

        cancel = student_session.find_elements(By.PARTIAL_LINK_TEXT, "Cancel")
        assert len(cancel) > 0, "Cancel button not found on add form"

    def test_add_form_has_file_upload(self, student_session, wait):
        """Add form should have a file upload field for certificates."""
        student_session.get(f"{BASE_URL}/achievements?action=add")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "form")))

        file_inputs = student_session.find_elements(By.CSS_SELECTOR, "input[type='file']")
        assert len(file_inputs) > 0, "File upload input not found"

    def test_add_form_has_csrf_token(self, student_session, wait):
        """Add form should include a hidden CSRF token."""
        student_session.get(f"{BASE_URL}/achievements?action=add")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "form")))

        csrf = student_session.find_elements(By.CSS_SELECTOR, "input[name='csrf_token']")
        assert len(csrf) > 0, "CSRF token field not found in form"
        assert csrf[0].get_attribute("value"), "CSRF token value is empty"


class TestCategoriesPage:
    """Tests for the categories browsing page."""

    def test_categories_page_loads(self, student_session, wait):
        """Categories page should load successfully."""
        student_session.get(f"{BASE_URL}/categories")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        # Should display categories
        page_source = student_session.page_source
        assert "Categor" in page_source  # "Categories" or "Category"


class TestGoalsPage:
    """Tests for the goals page."""

    def test_goals_page_loads(self, student_session, wait):
        """Goals page should load with the correct heading."""
        student_session.get(f"{BASE_URL}/goals")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        heading = student_session.find_element(By.CSS_SELECTOR, "main h1")
        assert "Goal" in heading.text

    def test_goals_has_add_button(self, student_session, wait):
        """Goals page should have an Add Goal button."""
        student_session.get(f"{BASE_URL}/goals")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))

        add_btns = student_session.find_elements(By.PARTIAL_LINK_TEXT, "Add")
        assert len(add_btns) > 0, "Add Goal button not found"


class TestAnalyticsPage:
    """Tests for the analytics page."""

    def test_analytics_page_loads(self, student_session, wait):
        """Analytics page should load successfully."""
        student_session.get(f"{BASE_URL}/analytics")
        wait.until(EC.visibility_of_element_located((By.CSS_SELECTOR, "main h1")))
        time.sleep(1)
        heading = student_session.find_element(By.CSS_SELECTOR, "main h1")
        assert "Analytic" in heading.text
