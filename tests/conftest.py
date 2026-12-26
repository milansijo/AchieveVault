"""
AchieveVault — Selenium Test Configuration
Shared fixtures for browser management, authentication helpers, and test data.
"""

import os
import pytest
import time
from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from webdriver_manager.chrome import ChromeDriverManager


# ── Test Data ────────────────────────────────────────────────────────────────

BASE_URL = "http://localhost:8080/AchievementTracker"

# These credentials must exist in the database before running the tests.
# Run `tests/seed_test_data.py` to create them automatically.
TEST_USERS = {
    "student": {
        "email": "selenium_student@test.com",
        "password": "Test@1234",
        "name": "Selenium Student",
        "role": "user",
    },
    "teacher": {
        "email": "selenium_teacher@test.com",
        "password": "Test@1234",
        "name": "Selenium Teacher",
        "role": "teacher",
    },
    "academic_admin": {
        "email": "selenium_admin@test.com",
        "password": "Test@1234",
        "name": "Selenium Admin",
        "role": "academic_admin",
    },
    "super_admin": {
        "email": "selenium_superadmin@test.com",
        "password": "Test@1234",
        "name": "Selenium SuperAdmin",
        "role": "super_admin",
    },
}


# ── Browser Fixtures ─────────────────────────────────────────────────────────

@pytest.fixture(scope="session")
def chrome_options():
    """Configure Chrome options for all tests."""
    opts = Options()
    opts.add_argument("--start-maximized")
    opts.add_argument("--disable-extensions")
    opts.add_argument("--disable-gpu")
    opts.add_argument("--no-sandbox")
    opts.add_argument("--disable-dev-shm-usage")
    # Keep rendering and CSS animations running when the test window is covered by other
    # windows. Otherwise Chrome pauses the page's fade-in animation, elements stay at
    # opacity 0, and Selenium reads empty text (flaky failures while the desktop is in use).
    opts.add_argument("--disable-backgrounding-occluded-windows")
    opts.add_argument("--disable-renderer-backgrounding")
    opts.add_argument("--disable-background-timer-throttling")
    # Set HEADLESS=1 to run without visible browser windows (CI, or while using the machine)
    if os.environ.get("HEADLESS") == "1":
        opts.add_argument("--headless=new")
        opts.add_argument("--window-size=1920,1080")
    return opts


@pytest.fixture(scope="function")
def driver(chrome_options):
    """Provide a fresh Chrome WebDriver for each test function."""
    service = Service(ChromeDriverManager().install())
    browser = webdriver.Chrome(service=service, options=chrome_options)
    browser.implicitly_wait(5)
    yield browser
    browser.quit()


@pytest.fixture(scope="function")
def wait(driver):
    """Provide a WebDriverWait instance (10-second timeout)."""
    return WebDriverWait(driver, 10)


# ── Authentication Helpers ───────────────────────────────────────────────────

def perform_login(driver, email, password):
    """
    Navigate to the login page and authenticate with the given credentials.
    Returns the driver after login submission for assertion in the calling test.
    """
    driver.get(f"{BASE_URL}/login.jsp")
    # Wait for login form to be present
    WebDriverWait(driver, 10).until(
        EC.presence_of_element_located((By.ID, "email"))
    )
    driver.find_element(By.ID, "email").clear()
    driver.find_element(By.ID, "email").send_keys(email)
    driver.find_element(By.ID, "password").clear()
    driver.find_element(By.ID, "password").send_keys(password)
    driver.find_element(By.CSS_SELECTOR, "button[type='submit']").click()
    # Give the server a moment to process the redirect
    time.sleep(1)
    return driver


@pytest.fixture
def student_session(driver):
    """Log in as a student and return the driver."""
    creds = TEST_USERS["student"]
    return perform_login(driver, creds["email"], creds["password"])


@pytest.fixture
def teacher_session(driver):
    """Log in as a teacher and return the driver."""
    creds = TEST_USERS["teacher"]
    return perform_login(driver, creds["email"], creds["password"])


@pytest.fixture
def admin_session(driver):
    """Log in as an academic admin and return the driver."""
    creds = TEST_USERS["academic_admin"]
    return perform_login(driver, creds["email"], creds["password"])


@pytest.fixture
def superadmin_session(driver):
    """Log in as a super admin and return the driver."""
    creds = TEST_USERS["super_admin"]
    return perform_login(driver, creds["email"], creds["password"])
