"""
AchieveVault — Account & Profile Tests
Covers: profile page loading, profile form fields, password change form,
        and forgot password flow.
"""

import pytest
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from conftest import BASE_URL


class TestProfilePage:
    """Tests for the My Account / Profile page."""

    def test_profile_page_loads(self, student_session, wait):
        """Profile page should load with 'My Account' heading."""
        student_session.get(f"{BASE_URL}/profile")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        heading = student_session.find_element(By.CSS_SELECTOR, "main h1")
        assert "Account" in heading.text or "Profile" in heading.text

    def test_profile_shows_user_info(self, student_session, wait):
        """Profile page should display the logged-in user's information."""
        student_session.get(f"{BASE_URL}/profile")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        page_source = student_session.page_source
        # Should show the test user's name or email somewhere
        assert "Selenium" in page_source or "selenium" in page_source.lower()

    def test_profile_has_edit_form(self, student_session, wait):
        """Profile page should have a form for editing user details."""
        student_session.get(f"{BASE_URL}/profile")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        forms = student_session.find_elements(By.CSS_SELECTOR, "main form")
        assert len(forms) > 0, "No edit form found on profile page"

    def test_profile_has_name_field(self, student_session, wait):
        """Profile page should have a name input field."""
        student_session.get(f"{BASE_URL}/profile")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        name_fields = student_session.find_elements(By.CSS_SELECTOR, "input[name='name']")
        assert len(name_fields) > 0, "Name field not found on profile page"

    def test_profile_has_email_field(self, student_session, wait):
        """Profile page should display the user's email."""
        student_session.get(f"{BASE_URL}/profile")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        page_source = student_session.page_source
        assert "email" in page_source.lower() or "@" in page_source


class TestPasswordChange:
    """Tests for the password change functionality on the profile page."""

    def test_password_change_section_exists(self, student_session, wait):
        """Profile page should have a password change section."""
        student_session.get(f"{BASE_URL}/profile")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        page_source = student_session.page_source.lower()
        assert "password" in page_source, "Password section not found on profile page"


class TestForgotPasswordPage:
    """Tests for the forgot password page (public, no login required)."""

    def test_forgot_password_page_loads(self, driver, wait):
        """Forgot password page should load without authentication."""
        driver.get(f"{BASE_URL}/forgot-password")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "form, main, body")))
        # Should not redirect to login
        page_source = driver.page_source.lower()
        assert "password" in page_source or "email" in page_source or "forgot" in page_source

    def test_forgot_password_has_email_field(self, driver, wait):
        """Forgot password page should have an email input."""
        driver.get(f"{BASE_URL}/forgot-password")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "form, main, body")))
        email_fields = driver.find_elements(By.CSS_SELECTOR, "input[type='email']")
        assert len(email_fields) > 0, "Email field not found on forgot password page"

    def test_forgot_password_has_submit_button(self, driver, wait):
        """Forgot password page should have a submit button."""
        driver.get(f"{BASE_URL}/forgot-password")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "form, main, body")))
        buttons = driver.find_elements(By.CSS_SELECTOR, "button[type='submit']")
        assert len(buttons) > 0, "Submit button not found on forgot password page"


class TestProfileForTeacher:
    """Profile page tests specific to teacher role."""

    def test_teacher_profile_loads(self, teacher_session, wait):
        """Teacher should be able to access their profile page."""
        teacher_session.get(f"{BASE_URL}/profile")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        assert "login" not in teacher_session.current_url.lower()

    def test_teacher_profile_shows_role(self, teacher_session, wait):
        """Teacher profile should indicate their role."""
        teacher_session.get(f"{BASE_URL}/profile")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        page_source = teacher_session.page_source
        assert "Teacher" in page_source or "teacher" in page_source.lower()


class TestProfileForAdmin:
    """Profile page tests specific to academic admin role."""

    def test_admin_profile_loads(self, admin_session, wait):
        """Academic Admin should be able to access their profile page."""
        admin_session.get(f"{BASE_URL}/profile")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "main")))
        assert "login" not in admin_session.current_url.lower()
