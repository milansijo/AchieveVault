"""
AchieveVault — Authentication & Login Tests
Covers: login flow, invalid credentials, role-based routing, logout, session guards.
"""

import pytest
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from conftest import BASE_URL, TEST_USERS, perform_login


class TestLoginPage:
    """Tests for the login page UI and structure."""

    def test_login_page_loads(self, driver, wait):
        """Login page should load with the correct title and form elements."""
        driver.get(f"{BASE_URL}/login.jsp")
        wait.until(EC.presence_of_element_located((By.ID, "email")))

        assert "AchieveVault" in driver.title
        assert driver.find_element(By.ID, "email").is_displayed()
        assert driver.find_element(By.ID, "password").is_displayed()
        assert driver.find_element(By.CSS_SELECTOR, "button[type='submit']").is_displayed()

    def test_login_page_has_branding(self, driver, wait):
        """Login page should display the AchieveVault logo/brand name."""
        driver.get(f"{BASE_URL}/login.jsp")
        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, ".auth-logo")))

        logo = driver.find_element(By.CSS_SELECTOR, ".auth-logo")
        assert "AchieveVault" in logo.text

    def test_login_page_has_forgot_password_link(self, driver, wait):
        """Login page should have a 'Forgot password?' link."""
        driver.get(f"{BASE_URL}/login.jsp")
        wait.until(EC.presence_of_element_located((By.ID, "email")))

        links = driver.find_elements(By.LINK_TEXT, "Forgot password?")
        assert len(links) > 0, "Forgot password link not found"

    def test_password_toggle_button_exists(self, driver, wait):
        """Login page should have a password visibility toggle button."""
        driver.get(f"{BASE_URL}/login.jsp")
        wait.until(EC.presence_of_element_located((By.ID, "password")))

        toggle = driver.find_elements(By.CSS_SELECTOR, ".password-toggle-btn")
        assert len(toggle) > 0, "Password toggle button not found"


class TestLoginValidation:
    """Tests for login credential validation."""

    def test_empty_email_blocked_by_browser(self, driver, wait):
        """Submitting with empty email should be blocked by HTML5 validation."""
        driver.get(f"{BASE_URL}/login.jsp")
        wait.until(EC.presence_of_element_located((By.ID, "email")))

        driver.find_element(By.ID, "password").send_keys("anything")
        driver.find_element(By.CSS_SELECTOR, "button[type='submit']").click()

        # Should still be on login page since browser blocks the submit
        assert "login" in driver.current_url.lower() or "Login" in driver.title

    def test_empty_password_blocked_by_browser(self, driver, wait):
        """Submitting with empty password should be blocked by HTML5 validation."""
        driver.get(f"{BASE_URL}/login.jsp")
        wait.until(EC.presence_of_element_located((By.ID, "email")))

        driver.find_element(By.ID, "email").send_keys("test@example.com")
        driver.find_element(By.CSS_SELECTOR, "button[type='submit']").click()

        # Should still be on login page
        assert "login" in driver.current_url.lower() or "Login" in driver.title

    def test_invalid_credentials_show_error(self, driver, wait):
        """Login with wrong credentials should display an error message."""
        perform_login(driver, "nonexistent@email.com", "WrongPass@123")

        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, ".alert-danger")))
        error = driver.find_element(By.CSS_SELECTOR, ".alert-danger")
        assert error.is_displayed()

    def test_wrong_password_shows_error(self, driver, wait):
        """Login with correct email but wrong password should show error."""
        creds = TEST_USERS["student"]
        perform_login(driver, creds["email"], "TotallyWrong@999")

        wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, ".alert-danger")))
        error = driver.find_element(By.CSS_SELECTOR, ".alert-danger")
        assert error.is_displayed()


class TestRoleBasedRouting:
    """Tests for correct post-login routing per user role."""

    def test_student_redirects_to_dashboard(self, student_session, wait):
        """Student login should redirect to /dashboard."""
        wait.until(EC.url_contains("/dashboard"))
        assert "/dashboard" in student_session.current_url
        # Should NOT be the superadmin dashboard
        assert "/superadmin/" not in student_session.current_url

    def test_teacher_redirects_to_dashboard(self, teacher_session, wait):
        """Teacher login should redirect to /dashboard."""
        wait.until(EC.url_contains("/dashboard"))
        assert "/dashboard" in teacher_session.current_url

    def test_admin_redirects_to_dashboard(self, admin_session, wait):
        """Academic Admin login should redirect to /dashboard."""
        wait.until(EC.url_contains("/dashboard"))
        assert "/dashboard" in admin_session.current_url

    def test_superadmin_redirects_to_superadmin_dashboard(self, superadmin_session, wait):
        """Super Admin login should redirect to /superadmin/dashboard."""
        wait.until(EC.url_contains("/superadmin/dashboard"))
        assert "/superadmin/dashboard" in superadmin_session.current_url


class TestLogout:
    """Tests for the logout flow."""

    def test_logout_redirects_to_login(self, student_session, wait):
        """Logging out should redirect back to the login page."""
        student_session.get(f"{BASE_URL}/logout")
        wait.until(EC.url_contains("login"))
        assert "login" in student_session.current_url.lower()

    def test_logout_clears_session(self, student_session, wait):
        """After logout, accessing the dashboard should redirect to login."""
        student_session.get(f"{BASE_URL}/logout")
        wait.until(EC.url_contains("login"))

        # Try accessing protected page
        student_session.get(f"{BASE_URL}/dashboard")
        wait.until(EC.url_contains("login"))
        assert "login" in student_session.current_url.lower()


class TestSessionGuards:
    """Tests for session-based access control (unauthenticated access)."""

    def test_dashboard_requires_login(self, driver, wait):
        """Accessing /dashboard without login should redirect to login page."""
        driver.get(f"{BASE_URL}/dashboard")
        wait.until(EC.url_contains("login"))
        assert "login" in driver.current_url.lower()

    def test_achievements_requires_login(self, driver, wait):
        """Accessing /achievements without login should redirect to login page."""
        driver.get(f"{BASE_URL}/achievements")
        wait.until(EC.url_contains("login"))
        assert "login" in driver.current_url.lower()

    def test_admin_panel_requires_login(self, driver, wait):
        """Accessing /admin/achievements without login should redirect to login page."""
        driver.get(f"{BASE_URL}/admin/achievements")
        wait.until(EC.url_contains("login"))
        assert "login" in driver.current_url.lower()

    def test_superadmin_dashboard_requires_login(self, driver, wait):
        """Accessing /superadmin/dashboard without login should redirect to login page."""
        driver.get(f"{BASE_URL}/superadmin/dashboard")
        wait.until(EC.url_contains("login"))
        assert "login" in driver.current_url.lower()
