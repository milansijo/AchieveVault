"""
AchieveVault — Test Data Seeder
Seeds the MySQL database with test user accounts for all four roles.

Usage:
    python tests/seed_test_data.py

This script uses PBKDF2-HMAC-SHA256 (same algorithm as the Java app's
PasswordUtils) to hash the password "Test@1234" and inserts test users
directly into the `jm_achievement_tracker.users` table.

Prerequisites:
    pip install mysql-connector-python
"""

import hashlib
import base64
import os
import sys
import uuid

# ── PBKDF2 Password Hashing (mirrors Java PasswordUtils) ────────────────────

ITERATIONS = 65536
KEY_LENGTH = 256  # bits → 32 bytes
SALT_LENGTH = 16


def hash_password(password: str) -> str:
    """
    Hash a password using PBKDF2-HMAC-SHA256, producing the same format
    as the Java app: "iterations:salt(base64):hash(base64)"
    """
    salt = os.urandom(SALT_LENGTH)
    dk = hashlib.pbkdf2_hmac(
        "sha256",
        password.encode("utf-8"),
        salt,
        ITERATIONS,
        dklen=KEY_LENGTH // 8,  # 32 bytes
    )
    salt_b64 = base64.b64encode(salt).decode("ascii")
    hash_b64 = base64.b64encode(dk).decode("ascii")
    return f"{ITERATIONS}:{salt_b64}:{hash_b64}"


# ── Test Users ───────────────────────────────────────────────────────────────

PASSWORD = "Test@1234"

TEST_USERS = [
    {
        "id": f"test-student-{uuid.uuid4().hex[:8]}",
        "name": "Selenium Student",
        "email": "selenium_student@test.com",
        "role": "user",
        "institution": "Test Institution",
        "department": None,
    },
    {
        "id": f"test-teacher-{uuid.uuid4().hex[:8]}",
        "name": "Selenium Teacher",
        "email": "selenium_teacher@test.com",
        "role": "teacher",
        "institution": "Test Institution",
        "department": None,
    },
    {
        "id": f"test-admin-{uuid.uuid4().hex[:8]}",
        "name": "Selenium Admin",
        "email": "selenium_admin@test.com",
        "role": "academic_admin",
        "institution": "Test Institution",
        "department": None,
    },
    {
        "id": f"test-superadmin-{uuid.uuid4().hex[:8]}",
        "name": "Selenium SuperAdmin",
        "email": "selenium_superadmin@test.com",
        "role": "super_admin",
        "institution": "Test Institution",
        "department": None,
    },
]


# ── Database Seeding ─────────────────────────────────────────────────────────

def seed():
    try:
        import mysql.connector
    except ImportError:
        print("ERROR: mysql-connector-python is required.")
        print("  Install it with:  pip install mysql-connector-python")
        sys.exit(1)

    db_user = os.environ.get("DB_USER", "root")
    db_pass = os.environ.get("DB_PASSWORD", "root")
    db_host = os.environ.get("DB_HOST", "localhost")
    db_port = int(os.environ.get("DB_PORT", "3306"))
    db_name = "jm_achievement_tracker"

    print(f"Connecting to MySQL at {db_host}:{db_port} as '{db_user}'...")

    conn = mysql.connector.connect(
        host=db_host,
        port=db_port,
        user=db_user,
        password=db_pass,
        database=db_name,
    )
    cursor = conn.cursor()

    hashed = hash_password(PASSWORD)

    # Ensure the 'Test Institution' exists in the institutions table
    cursor.execute(
        "INSERT IGNORE INTO institutions (id, name) VALUES (%s, %s)",
        ("test-inst-001", "Test Institution"),
    )

    for user in TEST_USERS:
        # Delete existing test user with same email (idempotent re-runs)
        cursor.execute("DELETE FROM users WHERE email = %s", (user["email"],))

        cursor.execute(
            """
            INSERT INTO users (id, name, email, password, role, institution, department, is_active, profile_completeness)
            VALUES (%s, %s, %s, %s, %s, %s, %s, TRUE, 0)
            """,
            (
                user["id"],
                user["name"],
                user["email"],
                hashed,
                user["role"],
                user["institution"],
                user["department"],
            ),
        )
        print(f"  [OK] Created {user['role']:16s}  ->  {user['email']}")

    conn.commit()
    cursor.close()
    conn.close()

    print()
    print("=" * 60)
    print("Test accounts seeded successfully!")
    print(f"Password for all accounts: {PASSWORD}")
    print("=" * 60)


if __name__ == "__main__":
    seed()
