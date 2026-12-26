-- ============================================================
-- SUPER ADMIN MODULE MIGRATION
-- Run this against 'jm_achievement_tracker' database
-- ============================================================

-- 1. Add new columns to users table (skip if already exists)
-- 1. Add new columns to users table (safe: check before adding)
-- Add is_active column
SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'jm_achievement_tracker' AND TABLE_NAME = 'users' AND COLUMN_NAME = 'is_active');
SET @sql = IF(@col_exists = 0, 'ALTER TABLE users ADD COLUMN is_active BOOLEAN DEFAULT TRUE', 'SELECT 1');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Add created_by column
SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'jm_achievement_tracker' AND TABLE_NAME = 'users' AND COLUMN_NAME = 'created_by');
SET @sql = IF(@col_exists = 0, 'ALTER TABLE users ADD COLUMN created_by VARCHAR(50)', 'SELECT 1');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 2. Create student_groups table
CREATE TABLE IF NOT EXISTS student_groups (
    id VARCHAR(50) PRIMARY KEY,
    institution VARCHAR(255) NOT NULL,
    group_name VARCHAR(255) NOT NULL,
    course VARCHAR(255) NOT NULL,
    academic_year VARCHAR(50),
    description TEXT,
    is_archived BOOLEAN DEFAULT FALSE,
    created_by VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
);

-- 3. Create student_group_members table
CREATE TABLE IF NOT EXISTS student_group_members (
    id VARCHAR(50) PRIMARY KEY,
    group_id VARCHAR(50) NOT NULL,
    user_id VARCHAR(50) NOT NULL,
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_student_group (user_id),
    FOREIGN KEY (group_id) REFERENCES student_groups(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 4. Create group_teacher_assignments table
CREATE TABLE IF NOT EXISTS group_teacher_assignments (
    id VARCHAR(50) PRIMARY KEY,
    group_id VARCHAR(50) NOT NULL,
    teacher_id VARCHAR(50) NOT NULL,
    assigned_by VARCHAR(50),
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_teacher_group (group_id, teacher_id),
    FOREIGN KEY (group_id) REFERENCES student_groups(id) ON DELETE CASCADE,
    FOREIGN KEY (teacher_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (assigned_by) REFERENCES users(id) ON DELETE SET NULL
);

-- 5. Create activity_point_rules table
CREATE TABLE IF NOT EXISTS activity_point_rules (
    id VARCHAR(50) PRIMARY KEY,
    group_id VARCHAR(50) NOT NULL,
    category_id VARCHAR(50) NOT NULL,
    point_value INT NOT NULL DEFAULT 0,
    updated_by VARCHAR(50),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_rule (group_id, category_id),
    FOREIGN KEY (group_id) REFERENCES student_groups(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE,
    FOREIGN KEY (updated_by) REFERENCES users(id) ON DELETE SET NULL
);

-- 6. Create activity_point_log table
CREATE TABLE IF NOT EXISTS activity_point_log (
    id VARCHAR(50) PRIMARY KEY,
    achievement_id VARCHAR(50) NOT NULL,
    admin_user_id VARCHAR(50) NOT NULL,
    suggested_points INT DEFAULT 0,
    assigned_points INT NOT NULL DEFAULT 0,
    is_overridden BOOLEAN DEFAULT FALSE,
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (achievement_id) REFERENCES achievements(id) ON DELETE CASCADE,
    FOREIGN KEY (admin_user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 7. Create the initial super_admin account manually using a PBKDF2-SHA256 hash
-- Do NOT store plaintext passwords in SQL migrations.
-- Generate a hash using com.jmsolutionss.utils.PasswordUtils.hashPassword("<strong-password>")
-- and run:
-- INSERT INTO users (id, name, email, password, role, institution, department, is_active)
-- VALUES (UUID(), 'Super Admin', 'superadmin@yourdomain.com', '<pbkdf2-hash>', 'super_admin', NULL, NULL, TRUE);

-- Verify
SELECT '--- Migration Complete ---' AS status;
SELECT id, name, email, role, is_active FROM users WHERE role = 'super_admin';
