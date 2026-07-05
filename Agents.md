# CLAUDE.md — AchieveVault Project Guide
> This file tells Claude Code everything it needs to know about this project's
> structure, conventions, and patterns. Read this before making any changes.

---

## 1. Project Overview

**App Name:** AchieveVault — Personal Achievement Tracker  
**Purpose:** Students log academic/extracurricular achievements. Teachers review and forward them. Academic Admins give final approval and assign activity points.  
**PRD:** See `prd.md` in the project root for all planned feature requirements.

---

## 2. Tech Stack

| Layer | Technology |
|---|---|
| Frontend | JSP (JavaServer Pages), HTML, CSS, Bootstrap, Vanilla JavaScript |
| Backend | Java Servlets (Jakarta EE) |
| Database | MySQL |
| Server | Apache Tomcat |
| DB Driver | `mysql-connector-j-8.3.0.jar` |
| JSTL | `jakarta.servlet.jsp.jstl-3.0.1.jar` |
| Build | Manual (Eclipse-based, `deploy.bat` for deployment) |
| IDE | VS Code (`.vscode/settings.json` present) |

---

## 3. Project Root: `D:\jsp`

```
D:\jsp
├── CLAUDE.md                   ← this file
├── prd.md                      ← feature requirements
├── Instructions.md             ← project instructions
├── Guidelines.md               ← project guidelines
├── deploy.bat                  ← deployment script to Tomcat
├── sql/
│   └── schema.sql              ← full DB schema (always update this when adding tables)
├── src/main/java/com/jmsolutionss/
│   ├── dao/                    ← database access layer
│   ├── models/                 ← plain Java model classes
│   └── servlets/               ← all servlet controllers
├── src/main/webapp/
│   ├── *.jsp                   ← all JSP view pages (flat, no subdirectories)
│   ├── includes/               ← shared partials: header.jsp, sidebar.jsp, footer.jsp
│   ├── css/style.css           ← global stylesheet
│   ├── avatar/                 ← user avatar image storage
│   └── WEB-INF/
│       ├── web.xml             ← servlet/app config
│       └── lib/                ← JAR dependencies
└── bin/                        ← compiled .class files (auto-generated, do not edit)
```

---

## 4. Package Structure

**Base package:** `com.jmsolutionss`

| Sub-package | Path | Purpose |
|---|---|---|
| `com.jmsolutionss.dao` | `src/main/java/com/jmsolutionss/dao/` | DAO interfaces + implementations |
| `com.jmsolutionss.models` | `src/main/java/com/jmsolutionss/models/` | Plain Java model/entity classes |
| `com.jmsolutionss.servlets` | `src/main/java/com/jmsolutionss/servlets/` | All servlet controllers |

---

## 5. Existing Servlets & URL Mappings

All servlets use **`@WebServlet` annotations** (not `web.xml` mappings). When adding a new servlet, always use the annotation style.

| Servlet Class | URL Pattern | Responsibility |
|---|---|---|
| `LoginServlet` | `/LoginServlet` | Login form processing, session creation |
| `RegisterServlet` | `/RegisterServlet` | New student self-registration |
| `LogoutServlet` | `/logout` | Session invalidation |
| `DashboardServlet` | `/dashboard` | Student dashboard data |
| `AchievementServlet` | `/achievements` | Student achievement CRUD |
| `AdminServlet` | `/admin/achievements` | Academic Admin — view forwarded, approve/reject, assign points |
| `TeacherServlet` | `/teacher/students` | Teacher — view students, view achievements, forward/reject |
| `AnalyticsServlet` | `/analytics` | Chart and report data for students |
| `CategoryServlet` | `/categories` | Achievement category management |
| `GoalServlet` | `/goals` | Student goal setting and tracking |
| `ProfileServlet` | `/profile` | User profile view and edit |
| `AvatarServlet` | `/avatar/*` | Serve user avatar images |
| `FileServingServlet` | `/files/certificate`, `/files/...` | Serve uploaded certificate files |

### New Servlets to Add (per PRD)
When creating these, follow the same `@WebServlet` annotation pattern:

| Servlet to Create | Suggested URL | Responsibility |
|---|---|---|
| `SuperAdminServlet` | `/superadmin/dashboard` | Super Admin dashboard and routing |
| `UserManagementServlet` | `/superadmin/users` | Create/edit/deactivate Teacher and Admin accounts |
| `StudentGroupServlet` | `/superadmin/groups` | Create groups, assign students |
| `GroupTeacherServlet` | `/superadmin/group-teachers` | Assign/unassign teachers to groups |
| `ActivityPointRuleServlet` | `/superadmin/point-rules` | Read/write the point matrix |
| `ActivityPointLogServlet` | `/superadmin/point-log` | View audit log of point assignments |

---

## 6. Existing JSP Pages

All JSP pages live directly under `src/main/webapp/` (flat structure, no role-based subdirectories).

| JSP File | Served To | Purpose |
|---|---|---|
| `login.jsp` | All | Login form |
| `register.jsp` | Public | Student self-registration |
| `dashboard.jsp` | Student | Main student dashboard with charts |
| `achievements.jsp` | Student | List all achievements |
| `add_achievement.jsp` | Student | Form to add new achievement |
| `edit_achievement.jsp` | Student | Form to edit existing achievement |
| `add_goal.jsp` | Student | Create a new goal |
| `edit_goal.jsp` | Student | Edit a goal |
| `goals.jsp` | Student | List all goals |
| `analytics.jsp` | Student | Charts and reports |
| `categories.jsp` | Student | Browse categories |
| `category_achievements.jsp` | Student | Achievements in a category |
| `add_category.jsp` | Student/Admin | Add a new category |
| `edit_category.jsp` | Student/Admin | Edit a category |
| `account.jsp` | Student | Account/profile settings |
| `admin_dashboard.jsp` | Academic Admin | View forwarded achievements, approve/reject |
| `teacher_students.jsp` | Teacher | List of assigned students |
| `teacher_student_profile.jsp` | Teacher | Individual student achievement breakdown |
| `includes/header.jsp` | All | Shared HTML head and navbar |
| `includes/sidebar.jsp` | All | Shared sidebar nav (role-aware) |
| `includes/footer.jsp` | All | Shared footer |

### New JSP Pages to Add (per PRD)
Create these under `src/main/webapp/` following the same flat naming convention:

| JSP File to Create | Served To | Purpose |
|---|---|---|
| `superadmin_dashboard.jsp` | Super Admin | Overview cards and quick actions |
| `superadmin_users.jsp` | Super Admin | Tabbed list of Teachers / Admins / Students |
| `superadmin_create_user.jsp` | Super Admin | Form to create Teacher or Admin account |
| `superadmin_groups.jsp` | Super Admin | List all student groups |
| `superadmin_group_detail.jsp` | Super Admin | Assign students and teachers to a group |
| `superadmin_point_rules.jsp` | Super Admin | Editable point matrix grid |
| `superadmin_point_log.jsp` | Super Admin | Audit log of point assignments |

---

## 7. DAO Layer Conventions

Each entity follows this pattern:

```
I<Entity>DAO.java    ← interface defining method signatures
<Entity>DAO.java     ← implementation using JDBC
```

**Existing DAOs:**
- `IUserDAO` / `UserDAO` — user authentication and profile
- `IAchievementDAO` / `AchievementDAO` — achievement CRUD
- `ICategoryDAO` / `CategoryDAO` — category lookup
- `IGoalDAO` / `GoalDAO` — goal management

**When adding new DAOs** (e.g., `StudentGroupDAO`):
1. Create the interface `IStudentGroupDAO.java` first.
2. Create the implementation `StudentGroupDAO.java`.
3. Use `DBConnection.getConnection()` — never create a new connection manually.
4. Always close `Connection`, `PreparedStatement`, and `ResultSet` in a `finally` block.

---

## 8. Database Connection

**Class:** `com.jmsolutionss.dao.DBConnection`  
**Method:** `DBConnection.getConnection()` returns a `java.sql.Connection`  
**Database name:** `jm_achievement_tracker`  
**Driver JAR:** `WEB-INF/lib/mysql-connector-j-8.3.0.jar`

Always use `PreparedStatement` (never `Statement`) for all SQL queries to prevent SQL injection.

---

## 9. Session & Authentication Convention

After login, the following session attributes are set:

| Attribute Key | Type | Value |
|---|---|---|
| `"userId"` | `Integer` | Logged-in user's ID |
| `"username"` | `String` | User's display name |
| `"role"` | `String` | One of: `"user"`, `"teacher"`, `"academic_admin"`, `"super_admin"` |
| `"institution"` | `String` | User's institution name |

**Role guard pattern** used in every servlet's `doGet`/`doPost`:
```java
HttpSession session = request.getSession(false);
if (session == null || session.getAttribute("userId") == null) {
    response.sendRedirect(request.getContextPath() + "/LoginServlet");
    return;
}
String role = (String) session.getAttribute("role");
if (!"super_admin".equals(role)) {
    response.sendRedirect(request.getContextPath() + "/dashboard");
    return;
}
```
Always apply this guard at the top of every new servlet.

---

## 10. Existing Database Schema (Key Tables)

Full schema is in `sql/schema.sql`. Key tables:

```
users               — id, name, email, password, role, institution, profile_completeness, is_active
categories          — id, name, type, icon, parent_id
achievements        — id, user_id, category_id, title, description, date, status, file_path, activity_points
goals               — id, user_id, title, target, current_progress, deadline
goal_achievements   — goal_id, achievement_id  (many-to-many)
```

**Achievement status flow:**
`pending` → `forwarded` → `approved` (or `rejected` at any stage)

### New Tables to Add (per PRD)
Always add the corresponding `CREATE TABLE` SQL to `sql/schema.sql` when creating new tables:

```
student_groups          — id, institution, group_name, course, academic_year, is_archived, created_by
student_group_members   — id, group_id, user_id (UNIQUE — one group per student)
group_teacher_assignments — id, group_id, teacher_id, assigned_by
activity_point_rules    — id, group_id, category_id, point_value, updated_by (UNIQUE group+category)
activity_point_log      — id, achievement_id, admin_user_id, suggested_points, assigned_points, is_overridden
```

Also add to `users` table:
```sql
ALTER TABLE users
  MODIFY COLUMN role ENUM('user','teacher','academic_admin','super_admin') DEFAULT 'user',
  ADD COLUMN is_active BOOLEAN DEFAULT TRUE,
  ADD COLUMN created_by INT;
```

---

## 11. Sidebar & Navigation Convention

`includes/sidebar.jsp` is role-aware. It uses `session.getAttribute("role")` to show/hide navigation links. When adding a new role (`super_admin`), add a new `<c:when>` block to the sidebar for Super Admin links.

Example pattern already used:
```jsp
<c:choose>
  <c:when test="${sessionScope.role == 'teacher'}">
    <!-- teacher nav links -->
  </c:when>
  <c:when test="${sessionScope.role == 'academic_admin'}">
    <!-- admin nav links -->
  </c:when>
  <c:otherwise>
    <!-- student nav links -->
  </c:otherwise>
</c:choose>
```
Add a new `<c:when test="${sessionScope.role == 'super_admin'}">` block for the Super Admin sidebar.

---

## 12. Adding a New Feature — Checklist

Follow this order every time:

- [ ] 1. Update `sql/schema.sql` with any new tables or ALTER statements.
- [ ] 2. Create the Model class in `com.jmsolutionss.models`.
- [ ] 3. Create the DAO interface in `com.jmsolutionss.dao`.
- [ ] 4. Implement the DAO in `com.jmsolutionss.dao` using `DBConnection.getConnection()`.
- [ ] 5. Create the Servlet in `com.jmsolutionss.servlets` with `@WebServlet` annotation.
- [ ] 6. Add role guard at the top of every new Servlet's `doGet` and `doPost`.
- [ ] 7. Create the JSP page(s) in `src/main/webapp/`.
- [ ] 8. Include `header.jsp`, `sidebar.jsp`, and `footer.jsp` in every new JSP.
- [ ] 9. Update `includes/sidebar.jsp` if a new nav link is needed.
- [ ] 10. Run `deploy.bat` to compile and deploy to Tomcat.

---

## 13. Code Style Conventions

- **Indentation:** 4 spaces (Java), 2 spaces (JSP/HTML).
- **Servlet pattern:** Use `doGet` for page loads, `doPost` for form submissions. Redirect after POST (PRG pattern).
- **JSP pattern:** Servlets set request attributes via `request.setAttribute(...)`, then `RequestDispatcher.forward(...)` to the JSP. JSPs only display data — no business logic in JSP.
- **Error handling:** On validation failure in a Servlet, set a `request.setAttribute("error", "message")` and forward back to the form JSP.
- **Naming:** Servlet classes end in `Servlet`. DAO interfaces start with `I`. Model classes are singular nouns (`User`, `Achievement`).
- **No raw SQL in Servlets:** All DB queries go through DAO classes.

---

## 14. Deployment

```bat
deploy.bat
```
This script compiles the project and deploys the WAR to Apache Tomcat. Run it from `D:\jsp` after any Java or JSP changes. No Maven or Gradle — manual classpath build.

---

## 15. Key Files to Reference When Making Changes

| Task | Files to read first |
|---|---|
| Adding a new role or auth check | `LoginServlet.java`, `UserDAO.java`, `sidebar.jsp` |
| Adding a new achievement action | `AchievementServlet.java`, `AchievementDAO.java`, `achievements.jsp` |
| Modifying Teacher workflow | `TeacherServlet.java`, `teacher_students.jsp`, `teacher_student_profile.jsp` |
| Modifying Admin approval | `AdminServlet.java`, `admin_dashboard.jsp` |
| Changing DB schema | `sql/schema.sql`, `DBConnection.java` |
| Changing navigation | `includes/sidebar.jsp`, `includes/header.jsp` |