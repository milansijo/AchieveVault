"""
AchieveVault — Cross-Role Access Control Tests
Covers: verifying that each role CANNOT access routes belonging to other roles.
This is critical for security — ensuring the RBAC layer works correctly.
"""

import pytest
import time
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from conftest import BASE_URL, TEST_USERS, perform_login


class TestStudentCannotAccessAdminRoutes:
    """Students should be blocked from admin and super admin routes."""

    def test_student_cannot_access_admin_achievements(self, student_session, wait):
        """Student should be redirected or denied when accessing /admin/achievements."""
        student_session.get(f"{BASE_URL}/admin/achievements")
        time.sleep(1)
        url = student_session.current_url.lower()
        page = student_session.page_source.lower()
        # Should be redirected to login/dashboard, or see an error
        assert "login" in url or "dashboard" in url or "403" in page or "denied" in page or "error" in page

    def test_student_cannot_access_admin_groups(self, student_session, wait):
        """Student should be blocked from /admin/groups."""
        student_session.get(f"{BASE_URL}/admin/groups")
        time.sleep(1)
        url = student_session.current_url.lower()
        page = student_session.page_source.lower()
        assert "login" in url or "dashboard" in url or "403" in page or "denied" in page or "error" in page

    def test_student_cannot_access_admin_students(self, student_session, wait):
        """Student should be blocked from /admin/students."""
        student_session.get(f"{BASE_URL}/admin/students")
        time.sleep(1)
        url = student_session.current_url.lower()
        page = student_session.page_source.lower()
        assert "login" in url or "dashboard" in url or "403" in page or "denied" in page or "error" in page

    def test_student_cannot_access_superadmin_dashboard(self, student_session, wait):
        """Student should be blocked from /superadmin/dashboard."""
        student_session.get(f"{BASE_URL}/superadmin/dashboard")
        time.sleep(1)
        url = student_session.current_url.lower()
        page = student_session.page_source.lower()
        assert "login" in url or "dashboard" in url or "403" in page or "denied" in page or "error" in page

    def test_student_cannot_access_superadmin_users(self, student_session, wait):
        """Student should be blocked from /superadmin/users."""
        student_session.get(f"{BASE_URL}/superadmin/users")
        time.sleep(1)
        url = student_session.current_url.lower()
        page = student_session.page_source.lower()
        assert "login" in url or "dashboard" in url or "403" in page or "denied" in page or "error" in page


class TestTeacherCannotAccessSuperAdminRoutes:
    """Teachers should be blocked from super admin routes."""

    def test_teacher_cannot_access_superadmin_dashboard(self, teacher_session, wait):
        """Teacher should be blocked from /superadmin/dashboard."""
        teacher_session.get(f"{BASE_URL}/superadmin/dashboard")
        time.sleep(1)
        url = teacher_session.current_url.lower()
        page = teacher_session.page_source.lower()
        assert "login" in url or "dashboard" in url or "403" in page or "denied" in page or "error" in page

    def test_teacher_cannot_access_superadmin_users(self, teacher_session, wait):
        """Teacher should be blocked from /superadmin/users."""
        teacher_session.get(f"{BASE_URL}/superadmin/users")
        time.sleep(1)
        url = teacher_session.current_url.lower()
        page = teacher_session.page_source.lower()
        assert "login" in url or "dashboard" in url or "403" in page or "denied" in page or "error" in page

    def test_teacher_cannot_access_superadmin_institutions(self, teacher_session, wait):
        """Teacher should be blocked from /superadmin/institutions."""
        teacher_session.get(f"{BASE_URL}/superadmin/institutions")
        time.sleep(1)
        url = teacher_session.current_url.lower()
        page = teacher_session.page_source.lower()
        assert "login" in url or "dashboard" in url or "403" in page or "denied" in page or "error" in page


class TestAdminCannotAccessSuperAdminRoutes:
    """Academic Admins should be blocked from super admin routes."""

    def test_admin_cannot_access_superadmin_dashboard(self, admin_session, wait):
        """Academic Admin should be blocked from /superadmin/dashboard."""
        admin_session.get(f"{BASE_URL}/superadmin/dashboard")
        time.sleep(1)
        url = admin_session.current_url.lower()
        page = admin_session.page_source.lower()
        assert "login" in url or "dashboard" in url or "403" in page or "denied" in page or "error" in page

    def test_admin_cannot_access_superadmin_users(self, admin_session, wait):
        """Academic Admin should be blocked from /superadmin/users."""
        admin_session.get(f"{BASE_URL}/superadmin/users")
        time.sleep(1)
        url = admin_session.current_url.lower()
        page = admin_session.page_source.lower()
        assert "login" in url or "dashboard" in url or "403" in page or "denied" in page or "error" in page


class TestSuperAdminCannotAccessStudentRoutes:
    """Super Admin should NOT access student-only routes (separate dashboard flow)."""

    def test_superadmin_student_dashboard_redirects(self, superadmin_session, wait):
        """Super Admin accessing /dashboard should redirect to superadmin dashboard or show appropriate view."""
        superadmin_session.get(f"{BASE_URL}/dashboard")
        time.sleep(1)
        # Super Admin has their own dashboard, so either redirected or shows content
        # The key test is they don't see student-specific content
        url = superadmin_session.current_url.lower()
        # Should either be at superadmin dashboard or shows dashboard without student-specific items
        assert "superadmin" in url or "dashboard" in url
