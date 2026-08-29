import os
import time
from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from webdriver_manager.chrome import ChromeDriverManager

BASE_URL = "http://localhost:8080/AchievementTracker"
SCREENSHOT_DIR = "d:/jsp/screenshotts"

# Ensure the screenshots directory exists
os.makedirs(SCREENSHOT_DIR, exist_ok=True)

def setup_driver():
    opts = Options()
    opts.add_argument("--start-maximized")
    opts.add_argument("--disable-extensions")
    opts.add_argument("--disable-gpu")
    opts.add_argument("--headless=new") # Run in headless mode so it doesn't pop up
    opts.add_argument("--window-size=1920,1080")
    service = Service(ChromeDriverManager().install())
    driver = webdriver.Chrome(service=service, options=opts)
    driver.implicitly_wait(5)
    return driver

def login(driver, email, password):
    driver.get(f"{BASE_URL}/logout") # Ensure logged out
    time.sleep(1)
    driver.get(f"{BASE_URL}/login.jsp")
    WebDriverWait(driver, 10).until(EC.presence_of_element_located((By.ID, "email")))
    driver.find_element(By.ID, "email").clear()
    driver.find_element(By.ID, "email").send_keys(email)
    driver.find_element(By.ID, "password").clear()
    driver.find_element(By.ID, "password").send_keys(password)
    driver.find_element(By.CSS_SELECTOR, "button[type='submit']").click()
    time.sleep(2) # Wait for page load

def take_screenshots():
    driver = setup_driver()
    try:
        # --- 1. Login Page ---
        driver.get(f"{BASE_URL}/logout")
        time.sleep(1)
        driver.get(f"{BASE_URL}/login.jsp")
        time.sleep(1)
        driver.save_screenshot(os.path.join(SCREENSHOT_DIR, "01_login_page.png"))
        print("Captured: Login Page")

        # --- 2. Student Views ---
        login(driver, "selenium_student@test.com", "Test@1234")
        
        # Dashboard
        driver.save_screenshot(os.path.join(SCREENSHOT_DIR, "02_student_dashboard.png"))
        print("Captured: Student Dashboard")
        
        # Achievements List
        driver.get(f"{BASE_URL}/achievements")
        time.sleep(1)
        driver.save_screenshot(os.path.join(SCREENSHOT_DIR, "03_student_achievements_list.png"))
        print("Captured: Student Achievements List")
        
        # Add Achievement Form
        driver.get(f"{BASE_URL}/achievements?action=add")
        time.sleep(1)
        driver.save_screenshot(os.path.join(SCREENSHOT_DIR, "04_add_achievement_form.png"))
        print("Captured: Add Achievement Form")

        # --- 3. Teacher Views ---
        login(driver, "selenium_teacher@test.com", "Test@1234")
        
        # Teacher Dashboard
        driver.save_screenshot(os.path.join(SCREENSHOT_DIR, "05_teacher_dashboard.png"))
        print("Captured: Teacher Dashboard")

        # --- 4. Academic Admin Views ---
        login(driver, "selenium_admin@test.com", "Test@1234")
        
        # Admin Dashboard
        driver.save_screenshot(os.path.join(SCREENSHOT_DIR, "06_admin_dashboard.png"))
        print("Captured: Admin Dashboard")
        
        # Admin User Management
        driver.get(f"{BASE_URL}/admin/students")
        time.sleep(1)
        driver.save_screenshot(os.path.join(SCREENSHOT_DIR, "07_admin_students_list.png"))
        print("Captured: Admin Students List")

        # --- 5. Super Admin Views ---
        login(driver, "selenium_superadmin@test.com", "Test@1234")
        
        # Super Admin Dashboard
        driver.save_screenshot(os.path.join(SCREENSHOT_DIR, "08_superadmin_dashboard.png"))
        print("Captured: Super Admin Dashboard")
        
        # Super Admin Institutions
        driver.get(f"{BASE_URL}/superadmin/institutions")
        time.sleep(1)
        driver.save_screenshot(os.path.join(SCREENSHOT_DIR, "09_superadmin_institutions.png"))
        print("Captured: Super Admin Institutions")

        print("\nAll screenshots saved successfully in the 'screenshotts' folder.")

    finally:
        driver.quit()

if __name__ == "__main__":
    take_screenshots()
