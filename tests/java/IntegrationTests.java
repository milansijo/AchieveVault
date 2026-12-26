import com.jmsolutionss.dao.*;
import com.jmsolutionss.models.*;

import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.ResultSet;
import java.util.*;

/**
 * Integration tests: real DAO classes against the real MySQL database
 * (jm_achievement_tracker). Needs DB_USER / DB_PASSWORD in the environment.
 * Creates a throw-away user + achievement (prefixed "it_") and deletes them at the end.
 */
public class IntegrationTests extends TestBase {

    public static void main(String[] args) {
        UserDAO users = new UserDAO();
        AchievementDAO achievements = new AchievementDAO();
        CategoryDAO categories = new CategoryDAO();
        String tag = "it_" + UUID.randomUUID().toString().substring(0, 8);
        String email = tag + "@integration.test";
        String[] userId = {null};
        String[] achId = {null};

        section("Database connectivity & schema");
        test("DBConnection.getConnection() opens a live connection", () -> {
            try (Connection c = DBConnection.getConnection()) { check(c.isValid(3), "connection not valid"); }
        });
        test("required tables exist", () -> {
            List<String> missing = new ArrayList<>();
            try (Connection c = DBConnection.getConnection()) {
                DatabaseMetaData md = c.getMetaData();
                for (String t : new String[]{"users", "achievements", "categories", "goals", "student_groups",
                        "student_group_members", "group_teacher_assignments", "activity_point_rules", "activity_point_log"}) {
                    try (ResultSet rs = md.getTables(c.getCatalog(), null, t, new String[]{"TABLE"})) {
                        if (!rs.next()) missing.add(t);
                    }
                }
            }
            check(missing.isEmpty(), "missing tables: " + missing);
        });

        try {
            section("UserDAO");
            test("registerUser inserts a new student", () -> {
                User u = new User();
                u.setName("Integration " + tag); u.setEmail(email); u.setPassword("Integr@t10n");
                u.setInstitution("Test Institution");
                check(users.registerUser(u), "insert failed");
                userId[0] = u.getId();
            });
            test("isEmailExists / getUserByEmail find the new user", () -> {
                check(users.isEmailExists(email), "email not found");
                User u = users.getUserByEmail(email);
                check(u != null, "null"); eq(userId[0], u.getId());
                eq("user", u.getRole());
            });
            test("password is stored hashed, not plaintext", () -> {
                check(users.getUserById(userId[0]).getPassword() == null, "DAO leaks password hash into User object");
                try (Connection c = DBConnection.getConnection();
                     java.sql.PreparedStatement ps = c.prepareStatement("SELECT password FROM users WHERE id = ?")) {
                    ps.setString(1, userId[0]);
                    try (ResultSet rs = ps.executeQuery()) {
                        check(rs.next(), "row missing");
                        String pw = rs.getString(1);
                        check(pw != null && !pw.contains("Integr@t10n") && pw.split(":").length == 3, "password not PBKDF2-hashed");
                    }
                }
            });
            test("loginUser succeeds with correct password", () -> check(users.loginUser(email, "Integr@t10n") != null, "login failed"));
            test("loginUser fails with wrong password", () -> check(users.loginUser(email, "wrong") == null, "login succeeded"));
            test("loginUser fails for unknown email", () -> check(users.loginUser("nobody_" + tag + "@x.test", "x") == null, "login succeeded"));
            test("loginUser is SQL-injection safe", () -> check(users.loginUser("' OR '1'='1", "' OR '1'='1") == null, "injection succeeded"));
            test("deactivated user cannot log in; reactivated can", () -> {
                check(users.deactivateUser(userId[0]), "deactivate failed");
                check(users.loginUser(email, "Integr@t10n") == null, "deactivated user logged in");
                check(users.activateUser(userId[0]), "activate failed");
                check(users.loginUser(email, "Integr@t10n") != null, "reactivated user cannot log in");
            });
            test("duplicate email registration is rejected", () -> {
                User dup = new User(); dup.setName("dup"); dup.setEmail(email); dup.setPassword("Integr@t10n"); dup.setInstitution("Test Institution");
                boolean ok = users.registerUser(dup);
                if (ok) users.deleteUser(dup.getId());
                check(!ok, "duplicate email accepted (no UNIQUE constraint on users.email)");
            });

            section("CategoryDAO");
            List<Category> cats = new ArrayList<>();
            test("getAllCategories returns seeded categories", () -> {
                cats.addAll(categories.getAllCategories());
                check(!cats.isEmpty(), "no categories in DB");
            });

            section("AchievementDAO (status workflow)");
            test("addAchievement creates a pending achievement", () -> {
                Achievement a = new Achievement();
                a.setUserId(userId[0]); a.setTitle("IT " + tag); a.setType("academic");
                a.setCategoryId(cats.isEmpty() ? null : cats.get(0).getId());
                a.setDescription("integration test"); a.setStatus("pending");
                a.setDate(java.sql.Date.valueOf("2026-01-15"));
                check(achievements.addAchievement(a), "insert failed");
                achId[0] = a.getId();
            });
            test("getAchievementById / getAchievementsByUserId return it", () -> {
                Achievement a = achievements.getAchievementById(achId[0]);
                check(a != null, "null"); eq("IT " + tag, a.getTitle()); eq("pending", a.getStatus());
                check(achievements.getAchievementsByUserId(userId[0]).stream().anyMatch(x -> x.getId().equals(achId[0])), "not in user list");
            });
            test("updateAchievement persists edits", () -> {
                Achievement a = achievements.getAchievementById(achId[0]);
                a.setTitle("IT edited " + tag);
                check(achievements.updateAchievement(a), "update failed");
                eq("IT edited " + tag, achievements.getAchievementById(achId[0]).getTitle());
            });
            test("pending -> forwarded (teacher)", () -> {
                check(achievements.updateAchievementStatus(achId[0], "forwarded"), "update failed");
                eq("forwarded", achievements.getAchievementById(achId[0]).getStatus());
            });
            test("forwarded -> approved with 15 points (admin)", () -> {
                check(achievements.updateAchievementStatusAndPoints(achId[0], "approved", 15), "update failed");
                Achievement a = achievements.getAchievementById(achId[0]);
                eq("approved", a.getStatus()); eq(15, a.getActivityPoints());
            });
            test("getTotalActivityPointsByUserId sums approved points", () -> eq(15, achievements.getTotalActivityPointsByUserId(userId[0])));
            test("getStatusCountsByUserId reflects approval", () -> {
                Map<String, Long> m = achievements.getStatusCountsByUserId(userId[0]);
                eq(1L, m.get("approved"));
            });
            test("deleteAchievement removes it", () -> {
                check(achievements.deleteAchievement(achId[0]), "delete failed");
                check(achievements.getAchievementById(achId[0]) == null, "still present");
                achId[0] = null;
            });
        } finally {
            section("Cleanup");
            test("remove test data", () -> {
                if (achId[0] != null) achievements.deleteAchievement(achId[0]);
                if (userId[0] != null) check(users.deleteUser(userId[0]), "could not delete test user");
                check(!users.isEmailExists(email), "test user still present");
            });
        }
        finish();
    }
}
