CREATE DATABASE IF NOT EXISTS jm_achievement_tracker;
USE jm_achievement_tracker;

CREATE TABLE IF NOT EXISTS users (
    id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) DEFAULT 'user',
    avatar VARCHAR(255),
    institution VARCHAR(150),
    department VARCHAR(100),
    admission_number VARCHAR(50),
    register_number VARCHAR(50),
    profile_completeness INT DEFAULT 0,
    course_id VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    created_by VARCHAR(50),
    temp_password VARCHAR(255),
    UNIQUE (institution, admission_number),
    UNIQUE (institution, register_number)
);

CREATE TABLE IF NOT EXISTS categories (
    id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    type ENUM('academic', 'extracurricular', 'professional') NOT NULL,
    icon VARCHAR(50),
    institution VARCHAR(150)
);

CREATE TABLE IF NOT EXISTS achievements (
    id VARCHAR(50) PRIMARY KEY,
    user_id VARCHAR(50) NOT NULL,
    title VARCHAR(200) NOT NULL,
    type ENUM('academic', 'extracurricular', 'professional') NOT NULL,
    category_id VARCHAR(50) NOT NULL,
    description TEXT,
    status ENUM('verified', 'pending', 'rejected', 'forwarded', 'approved') DEFAULT 'pending',
    activity_points INT DEFAULT 0,
    date DATE NOT NULL,
    document_url VARCHAR(255),
    file_name VARCHAR(255),
    file_type VARCHAR(100),
    file_size BIGINT DEFAULT 0,
    notes TEXT,
    prize_rank VARCHAR(50) DEFAULT NULL,
    is_highlighted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT,
    INDEX idx_user_date (user_id, date),
    INDEX idx_user_type (user_id, type),
    INDEX idx_user_status (user_id, status),
    INDEX idx_user_category (user_id, category_id)
);

CREATE TABLE IF NOT EXISTS goals (
    id VARCHAR(50) PRIMARY KEY,
    user_id VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    target_milestone VARCHAR(100),
    current_progress INT DEFAULT 0,
    target_date DATE,
    category_id VARCHAR(50),
    is_completed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS goal_achievements (
    goal_id VARCHAR(50) NOT NULL,
    achievement_id VARCHAR(50) NOT NULL,
    PRIMARY KEY (goal_id, achievement_id),
    FOREIGN KEY (goal_id) REFERENCES goals(id) ON DELETE CASCADE,
    FOREIGN KEY (achievement_id) REFERENCES achievements(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS category_targets (
    id VARCHAR(50) PRIMARY KEY,
    user_id VARCHAR(50) NOT NULL,
    category_id VARCHAR(50) NOT NULL,
    target_count INT NOT NULL,
    achieved_count INT DEFAULT 0,
    month_year VARCHAR(7) NOT NULL, -- Format: YYYY-MM
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE,
    UNIQUE (user_id, category_id, month_year)
);

-- Insert Default Categories
INSERT INTO categories (id, name, type, icon) VALUES 
('cat-acad-1', 'Academic Competitions', 'academic', 'bi-trophy'),
('cat-acad-2', 'Technical Events', 'academic', 'bi-laptop'),
('cat-acad-3', 'Research & Projects', 'academic', 'bi-journal-text'),
('cat-acad-4', 'Scholarships & Awards', 'academic', 'bi-award'),
('cat-acad-5', 'Certifications', 'academic', 'bi-patch-check'),
('cat-ext-1', 'Sports & Athletics', 'extracurricular', 'bi-dribbble'),
('cat-ext-2', 'Cultural Programs', 'extracurricular', 'bi-music-note-beamed'),
('cat-ext-3', 'Volunteering & Social Work', 'extracurricular', 'bi-heart'),
('cat-ext-4', 'Leadership & Clubs', 'extracurricular', 'bi-people'),
('cat-prof-1', 'Internships', 'professional', 'bi-briefcase'),
('cat-prof-2', 'Workshops & Seminars', 'professional', 'bi-easel'),
('cat-prof-3', 'Online Courses', 'professional', 'bi-laptop'),
('cat-prof-4', 'Publications', 'professional', 'bi-book')
ON DUPLICATE KEY UPDATE name=VALUES(name);

-- ============================================================
-- NOTIFICATIONS
-- ============================================================

CREATE TABLE IF NOT EXISTS notifications (
    id VARCHAR(50) PRIMARY KEY,
    user_id VARCHAR(50) NOT NULL,
    title VARCHAR(255),
    message TEXT,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================================
-- PASSWORD RESETS
-- ============================================================

CREATE TABLE IF NOT EXISTS password_resets (
    token VARCHAR(255) PRIMARY KEY,
    user_id VARCHAR(50) NOT NULL,
    expiry_timestamp TIMESTAMP NOT NULL,
    is_used BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================================
-- INSTITUTION MANAGEMENT (Super Admin — Dynamic Registration)
-- ============================================================

CREATE TABLE IF NOT EXISTS institutions (
    id         VARCHAR(50) PRIMARY KEY,
    name       VARCHAR(255) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- COURSE MANAGEMENT (Super Admin — Dynamic Registration)
-- ============================================================

CREATE TABLE IF NOT EXISTS courses (
    id          VARCHAR(50) PRIMARY KEY,
    institution VARCHAR(255) NOT NULL,
    department  VARCHAR(255),
    name        VARCHAR(255) NOT NULL,
    description TEXT,
    created_by  VARCHAR(50),
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
);

-- ============================================================
-- SUPER ADMIN MODULE TABLES (Phase 1)
-- ============================================================

-- Student groups (e.g., MCA 2024-2026, MBA Batch 2025)
CREATE TABLE IF NOT EXISTS student_groups (
    id VARCHAR(50) PRIMARY KEY,
    institution VARCHAR(255) NOT NULL,
    department VARCHAR(100),
    group_name VARCHAR(255) NOT NULL,
    course VARCHAR(255) NOT NULL,
    academic_year VARCHAR(50),
    description TEXT,
    is_archived BOOLEAN DEFAULT FALSE,
    created_by VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
);

-- One-to-many: a student belongs to exactly one group
CREATE TABLE IF NOT EXISTS student_group_members (
    id VARCHAR(50) PRIMARY KEY,
    group_id VARCHAR(50) NOT NULL,
    user_id VARCHAR(50) NOT NULL,
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_student_group (user_id),
    FOREIGN KEY (group_id) REFERENCES student_groups(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Many-to-many: teachers assigned to groups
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

-- Point rules per (group x category) — set by Super Admin
CREATE TABLE IF NOT EXISTS activity_point_rules (
    id VARCHAR(50) PRIMARY KEY,
    group_id VARCHAR(50) NOT NULL,
    category_id VARCHAR(50) NOT NULL,
    point_value INT NOT NULL DEFAULT 0,
    first_prize_points INT,
    second_prize_points INT,
    third_prize_points INT,
    updated_by VARCHAR(50),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_rule (group_id, category_id),
    FOREIGN KEY (group_id) REFERENCES student_groups(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE,
    FOREIGN KEY (updated_by) REFERENCES users(id) ON DELETE SET NULL
);

-- Audit log for every point assignment during approval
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

-- ============================================================
-- DEPARTMENT MANAGEMENT
-- ============================================================

CREATE TABLE IF NOT EXISTS departments (
    id             INT PRIMARY KEY AUTO_INCREMENT,
    name           VARCHAR(255) NOT NULL,
    institution_id VARCHAR(50) NOT NULL,
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (institution_id) REFERENCES institutions(id) ON DELETE CASCADE
);
