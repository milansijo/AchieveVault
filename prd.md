# Product Requirements Document (PRD)
## AchieveVault — Super Admin Module & Enhanced Control Features
**Version:** 1.0  
**Date:** May 2026  
**Project:** AchieveVault (Personal Achievement Tracker)  
**Stack:** JSP, Java Servlets, JDBC, MySQL, Apache Tomcat, Bootstrap

---

## 1. Executive Summary

AchieveVault currently operates with three user roles: **Student**, **Teacher**, and **Academic Admin**. While the core verification pipeline (Student → Teacher → Academic Admin) is functional, the system lacks a centralized administrative authority to manage the institutional structure itself — including creating user accounts, grouping students by course, assigning teachers to groups, and configuring activity point rules per category and course.

This PRD defines the requirements for introducing a **Super Admin Module** and enhancing the existing system with institutional management capabilities, dynamic activity point configuration, and structured course-based student groupings.

---

## 2. Problem Statement

| # | Current Limitation | Impact |
|---|---|---|
| 1 | No role exists to create Teacher or Academic Admin accounts — these must be manually inserted into the database. | High operational overhead; not scalable across institutions. |
| 2 | Students are not grouped by course/program. Teachers see an unfiltered list of all students under their institution. | Teachers cannot efficiently manage large student lists. |
| 3 | Activity points are assigned manually by the Academic Admin per achievement, one at a time, with no baseline or rule. | Inconsistent point assignment; subjective and time-consuming. |
| 4 | There is no way to define different point rules for different programs (e.g., MCA vs MBA). | Unfair or inconsistent reward structures across courses. |
| 5 | Teacher-to-student assignment is implicit (institution-level only), not explicit (group/course-level). | A teacher may review achievements for students they are not responsible for. |

---

## 3. Goals & Non-Goals

### Goals
- Introduce a **Super Admin** role with the highest system authority.
- Enable Super Admin to **create and manage** Teacher and Academic Admin user profiles.
- Enable Super Admin to **group students** by their course/program under an institution.
- Enable Super Admin to **assign Teachers** to specific student groups.
- Enable Super Admin to **configure activity point rules** per achievement category, per student group/course.
- Ensure all existing workflows (Student → Teacher → Academic Admin) remain intact and unaffected.

### Non-Goals
- Changing the core achievement verification pipeline (pending → forwarded → approved).
- Modifying the Student or Academic Admin interfaces in this phase.
- Multi-institution management (each Super Admin manages one institution).

---

## 4. User Roles (Updated)

```
ROLE HIERARCHY
══════════════════════════════════════════
  super_admin         ← NEW (highest authority)
      │
  academic_admin      ← existing (final approval + point assignment)
      │
  teacher             ← existing (first-level review + forward/reject)
      │
  user (student)      ← existing (submits achievements)
══════════════════════════════════════════
```

### 4.1 Super Admin (`role = 'super_admin'`)
- One Super Admin per institution (seeded manually or via a setup script).
- Has no involvement in the achievement verification pipeline.
- Exclusively manages the institutional structure, user provisioning, groupings, and point configuration.

---

## 5. Feature Requirements

---

### Feature 1: Super Admin — User Account Management

**Description:**  
The Super Admin can create, view, edit, and deactivate Teacher and Academic Admin accounts. Students self-register, so the Super Admin does not create student accounts, but can view and manage them.

#### 5.1.1 Create Teacher Profile
- **Fields required:** Full Name, Email, Password (auto-generated or set), Department, Institution (auto-filled from Super Admin's institution), Employee ID (optional).
- **On creation:** A row is inserted into the `users` table with `role = 'teacher'` and the Super Admin's `institution`.
- An automated email (or on-screen credential display) is shown to the Super Admin to share with the Teacher.

#### 5.1.2 Create Academic Admin Profile
- **Fields required:** Full Name, Email, Password, Department, Institution (auto-filled).
- **On creation:** A row is inserted into the `users` table with `role = 'academic_admin'`.

#### 5.1.3 View & Manage Profiles
- A tabbed interface showing: `Teachers` | `Academic Admins` | `Students`.
- Each row shows: Name, Email, Department, Status (Active/Inactive), Date Created, Actions (Edit | Deactivate).
- **Deactivating** a profile prevents login but does not delete the record (soft delete via an `is_active` boolean column).
- Super Admin can **reset passwords** for Teacher and Academic Admin accounts.

#### Acceptance Criteria
- [ ] Super Admin can create a Teacher account and the Teacher can log in immediately.
- [ ] Super Admin can create an Academic Admin account and the Academic Admin can log in.
- [ ] Deactivated users cannot log in and see an appropriate error message.
- [ ] Super Admin cannot modify student-submitted achievement data.

---

### Feature 2: Course-Based Student Grouping

**Description:**  
The Super Admin can define **student groups** based on course/program (e.g., MCA, MBA, B.Tech CSE) and assign registered students to those groups. A student belongs to exactly one group.

#### 5.2.1 Create a Student Group
- **Fields required:** Group Name (e.g., "MCA 2024–2026"), Course/Program, Academic Year, Institution (auto-filled), Description (optional).
- Groups are stored in a new `student_groups` table.

#### 5.2.2 Assign Students to a Group
- After creating a group, the Super Admin sees a list of all **unassigned students** from their institution.
- Students can be filtered by name or registration number.
- Super Admin selects one or more students via checkboxes and assigns them to the group.
- A student can only belong to **one group at a time**. Reassigning moves them from their current group.
- The assignment is stored in the `student_group_members` table.

#### 5.2.3 Manage Group Membership
- View current members of a group.
- Remove a student from a group (they become unassigned).
- Edit group metadata (name, academic year).
- Archive a group at the end of an academic year (hides it from active views without deletion).

#### Acceptance Criteria
- [ ] Super Admin can create a group named "MBA Batch 2025" and assign 40 students to it.
- [ ] A student cannot appear in two active groups simultaneously.
- [ ] Removing a student from a group does not delete their achievement data.
- [ ] Archived groups are hidden from active assignment views but remain in historical records.

---

### Feature 3: Teacher-to-Group Assignment

**Description:**  
The Super Admin assigns one or more Teachers to a specific student group. A Teacher can be responsible for multiple groups. A group can have multiple Teachers assigned to it.

#### 5.3.1 Assign Teacher to a Group
- From the Group detail page, the Super Admin sees an "Assign Teacher" panel.
- A searchable dropdown lists all active Teachers under the institution.
- Super Admin selects a Teacher and clicks "Assign".
- The mapping is stored in the `group_teacher_assignments` table.
- Multiple teachers can be assigned to one group (e.g., for different achievement types or subjects).

#### 5.3.2 Teacher Dashboard Impact
- After assignment, a Teacher's dashboard will **only show students belonging to their assigned groups**.
- The current behaviour (showing all institution students) is replaced by this filtered, group-scoped view.
- If a teacher is assigned to multiple groups, they see students from all their assigned groups combined.
- Pending achievements shown to a Teacher will be **filtered to only their assigned students**.

#### 5.3.3 Unassign Teacher
- Super Admin can remove a Teacher from a group at any time.
- Achievements already forwarded by that Teacher are not affected.

#### Acceptance Criteria
- [ ] A Teacher assigned only to "MCA 2024" cannot see students from "MBA 2025" in their dashboard.
- [ ] A Teacher assigned to two groups sees the merged student list.
- [ ] Unassigning a Teacher does not revert any achievement statuses they previously changed.

---

### Feature 4: Dynamic Activity Point Configuration

**Description:**  
The Super Admin defines a **point matrix** — a set of rules that determine how many activity points are awarded per achievement category, per student group. This eliminates the need for the Academic Admin to manually decide points for every individual achievement.

When the Academic Admin approves a forwarded achievement, the system **automatically suggests** (or auto-fills) the pre-configured point value based on the student's group and the achievement's category. The Academic Admin can override this value if needed.

#### 5.4.1 Point Matrix — Configuration Interface
- A table/grid interface where the Super Admin sets point values.
- **Rows:** Achievement Categories (as defined in the `categories` table — e.g., Sports & Athletics, Technical Events, Certifications, etc.)
- **Columns:** Student Groups (e.g., MCA 2024, MBA 2025, B.Tech CSE 2023)
- **Cells:** The numeric point value for that Category × Group combination.
- Default value for a cell is `0` (no points) until explicitly set.
- Super Admin can bulk-fill a row (same points for all groups) or set each cell individually.

**Example Point Matrix:**

| Category | MCA 2024–26 | MBA 2025–27 | B.Tech CSE |
|---|---|---|---|
| Technical Events | 15 | 10 | 20 |
| Certifications | 10 | 10 | 15 |
| Sports & Athletics | 5 | 5 | 5 |
| Extracurricular – Cultural | 8 | 12 | 8 |
| Leadership & Clubs | 10 | 15 | 10 |
| Internships | 20 | 25 | 20 |
| Volunteering | 5 | 8 | 5 |

#### 5.4.2 Point Rules Storage
- A new table `activity_point_rules` stores each (group_id, category_id) → point_value mapping.
- When a rule does not exist for a combination, the system defaults to `0` and flags it visually.

#### 5.4.3 Impact on Academic Admin Approval Workflow
- When the Academic Admin opens a `forwarded` achievement for approval:
  - The system looks up the student's group and the achievement's category.
  - It fetches the pre-configured point value from `activity_point_rules`.
  - The "Activity Points" field is **auto-populated** with this value.
  - The Academic Admin can **accept the suggested value** (approve as-is) or **manually override** it before approving.
  - The override is logged for audit purposes.
- If no rule is configured for that combination, the field remains blank and the Admin must enter manually (existing behaviour, with a warning shown).

#### 5.4.4 Audit Log
- Every point assignment (auto or manual) is logged in an `activity_point_log` table with: `achievement_id`, `admin_user_id`, `suggested_points`, `assigned_points`, `is_overridden` (boolean), `timestamp`.

#### Acceptance Criteria
- [ ] Super Admin can configure different point values for each category × group combination.
- [ ] When Academic Admin approves a student's achievement, the point field is pre-filled correctly based on the student's group and category.
- [ ] The Academic Admin can override the suggested value; the override is recorded.
- [ ] If no rule exists, the field is blank and a warning is shown: "No point rule configured for this category and group."
- [ ] Changing a rule does not retroactively alter already-approved achievements.

---

## 6. Database Schema Changes

### New Tables

```sql
-- Student groups (e.g., MCA 2024-2026, MBA Batch 2025)
CREATE TABLE student_groups (
    id              INT PRIMARY KEY AUTO_INCREMENT,
    institution     VARCHAR(255) NOT NULL,
    group_name      VARCHAR(255) NOT NULL,
    course          VARCHAR(255) NOT NULL,
    academic_year   VARCHAR(50),
    description     TEXT,
    is_archived     BOOLEAN DEFAULT FALSE,
    created_by      INT,                        -- FK → users.id (super_admin)
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(id)
);

-- Many-to-many: students ↔ groups (a student belongs to one active group)
CREATE TABLE student_group_members (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    group_id    INT NOT NULL,
    user_id     INT NOT NULL,                   -- FK → users.id (student)
    joined_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_student_group (user_id),  -- one group per student
    FOREIGN KEY (group_id) REFERENCES student_groups(id),
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Many-to-many: teachers ↔ groups
CREATE TABLE group_teacher_assignments (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    group_id    INT NOT NULL,
    teacher_id  INT NOT NULL,                   -- FK → users.id (teacher)
    assigned_by INT,                            -- FK → users.id (super_admin)
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_teacher_group (group_id, teacher_id),
    FOREIGN KEY (group_id) REFERENCES student_groups(id),
    FOREIGN KEY (teacher_id) REFERENCES users(id),
    FOREIGN KEY (assigned_by) REFERENCES users(id)
);

-- Point rules per (group × category)
CREATE TABLE activity_point_rules (
    id              INT PRIMARY KEY AUTO_INCREMENT,
    group_id        INT NOT NULL,
    category_id     INT NOT NULL,
    point_value     INT NOT NULL DEFAULT 0,
    updated_by      INT,                        -- FK → users.id (super_admin)
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_rule (group_id, category_id),
    FOREIGN KEY (group_id) REFERENCES student_groups(id),
    FOREIGN KEY (category_id) REFERENCES categories(id),
    FOREIGN KEY (updated_by) REFERENCES users(id)
);

-- Audit log for every point assignment during approval
CREATE TABLE activity_point_log (
    id                  INT PRIMARY KEY AUTO_INCREMENT,
    achievement_id      INT NOT NULL,
    admin_user_id       INT NOT NULL,
    suggested_points    INT,
    assigned_points     INT NOT NULL,
    is_overridden       BOOLEAN DEFAULT FALSE,
    override_reason     TEXT,
    logged_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (achievement_id) REFERENCES achievements(id),
    FOREIGN KEY (admin_user_id) REFERENCES users(id)
);
```

### Modifications to Existing Tables

```sql
-- Add super_admin to the role ENUM
ALTER TABLE users
  MODIFY COLUMN role ENUM('user', 'teacher', 'academic_admin', 'super_admin') DEFAULT 'user';

-- Add soft-delete support for Teacher/Admin profiles
ALTER TABLE users
  ADD COLUMN is_active BOOLEAN DEFAULT TRUE,
  ADD COLUMN created_by INT,
  ADD FOREIGN KEY (created_by) REFERENCES users(id);
```

---

## 7. New Servlets / Backend Components

| Servlet | Responsibility |
|---|---|
| `SuperAdminServlet` | Handles routing for all Super Admin actions (dashboard, user management, group management, point config). |
| `UserManagementServlet` | Create / edit / deactivate Teacher and Academic Admin profiles. Password reset. |
| `StudentGroupServlet` | Create / edit / archive groups. Assign / remove students. List group members. |
| `GroupTeacherServlet` | Assign / unassign Teachers to groups. List assignments. |
| `ActivityPointRuleServlet` | Read / write the point matrix (group × category). |
| `ActivityPointLogServlet` | Fetch audit log for Super Admin reporting. |

### Modification to Existing Servlets

- **`TeacherServlet`:** Modify student/achievement query to filter by `group_id` values the teacher is assigned to (via `group_teacher_assignments`), instead of filtering by `institution` alone.
- **`AdminServlet`:** On loading a forwarded achievement for approval, query `activity_point_rules` using the student's `group_id` and achievement's `category_id`. Pre-populate the activity points field. Log all approvals to `activity_point_log`.

---

## 8. New JSP Pages

| Page | Path (suggested) | Description |
|---|---|---|
| Super Admin Dashboard | `/superadmin/dashboard.jsp` | Summary cards: total teachers, total students, total groups, unassigned students count, unconfigured point rules count. |
| User Management | `/superadmin/users.jsp` | Tabbed view: Teachers / Admins / Students. Create, edit, deactivate. |
| Create User Form | `/superadmin/create-user.jsp` | Form to create Teacher or Academic Admin profile. |
| Student Groups List | `/superadmin/groups.jsp` | All groups with student count, teacher count, archive status. |
| Group Detail & Members | `/superadmin/group-detail.jsp` | Assign/remove students; assign/remove teachers; view members. |
| Point Matrix | `/superadmin/point-rules.jsp` | Grid table: rows = categories, columns = groups, cells = editable point values. Save as batch update. |
| Activity Point Audit Log | `/superadmin/point-log.jsp` | Paginated table of all point assignments, override flags, timestamps. |

---

## 9. UI/UX Requirements

### Super Admin Dashboard
- Sidebar navigation consistent with the existing admin sidebar style (Bootstrap-based).
- Warning banners for actionable gaps:
  - "X students are not assigned to any group."
  - "Y group–category combinations have no point rule configured."
- Quick-action buttons: "Create Teacher", "Create Group", "Configure Points".

### Point Matrix Grid
- Rendered as an HTML table with editable `<input type="number">` cells.
- Minimum value: `0`. Maximum value: configurable (suggested cap: `100`).
- "Save All" button submits all cell values in one batch POST request.
- Cells with value `0` should be visually distinct (e.g., light grey) to distinguish from intentionally assigned 0-point rules vs. unconfigured ones.
- On hover, a tooltip shows: "Group: MCA 2024 | Category: Technical Events".

### Academic Admin Approval Form (Modified)
- The activity points input field shows the auto-suggested value with a subtle badge: "Auto-suggested (15 pts)".
- If the Admin changes the value, a small text field for "Override Reason" appears (optional but encouraged).
- If no rule is configured: field is blank + yellow warning: "⚠️ No point rule set for this group and category. Enter manually."

---

## 10. Verification & Validation Rules

| Rule | Detail |
|---|---|
| Email uniqueness | Teacher/Admin email must be unique across all users in the system. |
| Student group membership | A student may belong to only one active group. Enforce at DB level (UNIQUE constraint) and at Servlet level. |
| Point value bounds | Activity point values must be integers ≥ 0. Servlet-side validation required. |
| Role immutability | Super Admin cannot change a user's role after creation (to prevent privilege escalation). Deactivation is the only recourse. |
| Self-protection | Super Admin cannot deactivate their own account. |
| Cascade behaviour | Deleting/archiving a group does NOT delete associated students or their achievements. |
| Retroactive rule protection | Changing a point rule does NOT retroactively update already-approved point assignments. |

---

## 11. Implementation Phases

### Phase 1 — Foundation (Week 1–2)
- Add `super_admin` role to the `users` table ENUM.
- Seed one Super Admin account per institution via SQL script or setup page.
- Build `SuperAdminServlet` with session-based role guard (`role = 'super_admin'` only).
- Build Super Admin Dashboard JSP (skeleton with placeholders).
- Implement User Management: Create Teacher & Academic Admin profiles, list and deactivate.

### Phase 2 — Student Grouping (Week 3–4)
- Create `student_groups` and `student_group_members` tables.
- Build `StudentGroupServlet` (create group, list groups, assign/remove students).
- Build Group List JSP and Group Detail JSP.
- Modify `TeacherServlet` to filter students by group assignment.

### Phase 3 — Teacher Assignment (Week 4–5)
- Create `group_teacher_assignments` table.
- Build `GroupTeacherServlet` (assign/unassign teachers to groups).
- Update Group Detail JSP to include Teacher Assignment panel.
- Test Teacher dashboard filtering end-to-end.

### Phase 4 — Activity Point Configuration (Week 5–6)
- Create `activity_point_rules` and `activity_point_log` tables.
- Build `ActivityPointRuleServlet` (read/write point matrix as batch).
- Build Point Matrix JSP with editable grid.
- Modify `AdminServlet` approval flow: auto-fetch rule, pre-populate field, log assignment.
- Build Audit Log JSP.

### Phase 5 — Testing & Refinement (Week 7)
- End-to-end testing of all four user roles together.
- Edge case testing: unassigned students, missing point rules, teacher reassignment.
- UI polish, error messaging, and validation feedback.

---

## 12. Open Questions / Decisions Required

| # | Question | Options |
|---|---|---|
| 1 | Should a student without a group assignment still be able to submit achievements? | A) Yes (normal flow, unassigned students appear under no teacher) — **Recommended** B) No (block submission until assigned) |
| 2 | Can a student be in multiple groups simultaneously (e.g., dual-degree)? | A) No — one group only (simpler, current spec) B) Yes — remove UNIQUE constraint on `student_group_members.user_id` |
| 3 | Should the Academic Admin be able to see and use the point matrix, or only the Super Admin? | A) Super Admin only — **Recommended** B) Both roles can view but only Super Admin can edit |
| 4 | Should override reasons in the approval flow be mandatory or optional? | A) Optional (just a text field) — **Recommended for Phase 1** B) Mandatory when the assigned value differs from suggested |
| 5 | How should password sharing work when Super Admin creates a Teacher account? | A) Display generated password once on screen B) Send email (requires email integration) C) Admin sets the password directly |

---

## 13. Out of Scope (Future Phases)

- Multi-institution Super Admin (a "Platform Admin" managing multiple institutions).
- Student self-service group requests (students request to join a group, Super Admin approves).
- Automated activity point suggestions based on ML/AI analysis of certificates.
- Bulk student import via CSV upload (assign many students to groups at once).
- Teacher performance analytics (how many achievements reviewed, approval rate, etc.).
- Mobile app support.

---

*Document prepared for AchieveVault development team. All schema changes should be reviewed by the backend lead before implementation. UI mockups to be created separately during Phase 1.*