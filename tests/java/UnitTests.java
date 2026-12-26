import com.jmsolutionss.filters.CsrfFilter;
import com.jmsolutionss.filters.SecurityHeadersFilter;
import com.jmsolutionss.models.User;
import com.jmsolutionss.utils.AuthUtils;
import com.jmsolutionss.utils.FileEncryptionUtil;
import com.jmsolutionss.utils.PasswordUtils;

import jakarta.servlet.FilterChain;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.lang.reflect.Proxy;
import java.util.*;

/**
 * Unit tests for AchieveVault (no JUnit dependency: a tiny built-in runner).
 * Servlet API objects are mocked with java.lang.reflect.Proxy.
 */
public class UnitTests extends TestBase {

    // ---------- Servlet mocks ----------
    static class Req {
        String method = "GET", uri = "/AchievementTracker/x", contentType = null;
        Map<String, String> params = new HashMap<>();
        Map<String, String> headers = new HashMap<>();
        Map<String, Object> sessionAttrs = null; // null => no session
        boolean secure = false;

        HttpSession session() {
            if (sessionAttrs == null) return null;
            return (HttpSession) Proxy.newProxyInstance(HttpSession.class.getClassLoader(),
                new Class[]{HttpSession.class}, (p, m, a) -> switch (m.getName()) {
                    case "getAttribute" -> sessionAttrs.get((String) a[0]);
                    case "setAttribute" -> { sessionAttrs.put((String) a[0], a[1]); yield null; }
                    default -> null;
                });
        }

        HttpServletRequest build() {
            return (HttpServletRequest) Proxy.newProxyInstance(HttpServletRequest.class.getClassLoader(),
                new Class[]{HttpServletRequest.class}, (p, m, a) -> switch (m.getName()) {
                    case "getSession" -> session();
                    case "getMethod" -> method;
                    case "getRequestURI" -> uri;
                    case "getContentType" -> contentType;
                    case "getParameter" -> params.get((String) a[0]);
                    case "getHeader" -> headers.get((String) a[0]);
                    case "getContextPath" -> "/AchievementTracker";
                    case "isSecure" -> secure;
                    default -> null;
                });
        }
    }

    static class Res {
        String redirect; Integer error; Map<String, String> headers = new HashMap<>();
        HttpServletResponse build() {
            return (HttpServletResponse) Proxy.newProxyInstance(HttpServletResponse.class.getClassLoader(),
                new Class[]{HttpServletResponse.class}, (p, m, a) -> {
                    switch (m.getName()) {
                        case "sendRedirect" -> redirect = (String) a[0];
                        case "sendError" -> error = (Integer) a[0];
                        case "setHeader" -> headers.put((String) a[0], (String) a[1]);
                        default -> {}
                    }
                    return null;
                });
        }
    }

    static boolean[] chainCalled = {false};
    static FilterChain chain() {
        chainCalled[0] = false;
        return (rq, rs) -> chainCalled[0] = true;
    }

    static User user(String role) { User u = new User(); u.setId("u1"); u.setRole(role); return u; }

    public static void main(String[] args) throws Exception {
        // ===== PasswordUtils =====
        section("PasswordUtils");
        test("hash has iterations:salt:hash format", () -> {
            String h = PasswordUtils.hashPassword("Secret@123");
            check(h != null && h.split(":").length == 3 && h.startsWith("65536:"), h);
        });
        test("same password hashes differently (random salt)", () ->
            check(!PasswordUtils.hashPassword("Secret@123").equals(PasswordUtils.hashPassword("Secret@123")), "salt not random"));
        test("verify accepts correct password", () ->
            check(PasswordUtils.verifyPassword("Secret@123", PasswordUtils.hashPassword("Secret@123")), "verify failed"));
        test("verify rejects wrong password", () ->
            check(!PasswordUtils.verifyPassword("secret@123", PasswordUtils.hashPassword("Secret@123")), "accepted wrong pw"));
        test("verify handles null/empty/malformed hashes", () -> {
            check(!PasswordUtils.verifyPassword(null, "x"), "null pw");
            check(!PasswordUtils.verifyPassword("a", null), "null hash");
            check(!PasswordUtils.verifyPassword("a", ""), "empty hash");
            check(!PasswordUtils.verifyPassword("a", "not-a-hash"), "malformed");
            check(!PasswordUtils.verifyPassword("a", "abc:!!:??"), "bad base64");
        });
        test("verify is compatible with Python seeder hashes (fixed vector)", () -> {
            // PBKDF2-HMAC-SHA256, 1000 iters, salt=16 zero bytes, pw "Test@1234"
            String salt = Base64.getEncoder().encodeToString(new byte[16]);
            javax.crypto.SecretKeyFactory f = javax.crypto.SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256");
            byte[] dk = f.generateSecret(new javax.crypto.spec.PBEKeySpec("Test@1234".toCharArray(), new byte[16], 1000, 256)).getEncoded();
            check(PasswordUtils.verifyPassword("Test@1234", "1000:" + salt + ":" + Base64.getEncoder().encodeToString(dk)), "iteration count not honoured");
        });
        test("hashPassword returns null for null/empty", () -> {
            check(PasswordUtils.hashPassword(null) == null, "null");
            check(PasswordUtils.hashPassword("") == null, "empty");
        });
        test("password policy accepts strong password", () -> check(PasswordUtils.isValidPassword("Abcdef1!"), "rejected"));
        test("password policy rejects weak passwords", () -> {
            for (String p : new String[]{null, "Ab1!", "abcdefg1!", "ABCDEFG1!", "Abcdefgh!", "Abcdefgh1"})
                check(!PasswordUtils.isValidPassword(p), "accepted: " + p);
        });

        // ===== AuthUtils =====
        section("AuthUtils (role guard)");
        test("no session -> redirect to /LoginServlet", () -> {
            Req q = new Req(); Res r = new Res();
            check(AuthUtils.requireLogin(q.build(), r.build()) == null, "returned user");
            eq("/AchievementTracker/LoginServlet", r.redirect);
        });
        test("session without user -> redirect to login", () -> {
            Req q = new Req(); q.sessionAttrs = new HashMap<>(); Res r = new Res();
            check(AuthUtils.requireLogin(q.build(), r.build()) == null, "returned user");
            eq("/AchievementTracker/LoginServlet", r.redirect);
        });
        test("logged in -> returns user, no redirect", () -> {
            Req q = new Req(); q.sessionAttrs = new HashMap<>(Map.of("user", user("user"))); Res r = new Res();
            check(AuthUtils.requireLogin(q.build(), r.build()) != null, "null user");
            check(r.redirect == null, "redirected");
        });
        test("wrong role -> redirect to /dashboard", () -> {
            Req q = new Req(); q.sessionAttrs = new HashMap<>(Map.of("user", user("user"))); Res r = new Res();
            check(AuthUtils.requireRole(q.build(), r.build(), "super_admin") == null, "allowed");
            eq("/AchievementTracker/dashboard", r.redirect);
        });
        test("one of several allowed roles -> allowed", () -> {
            Req q = new Req(); q.sessionAttrs = new HashMap<>(Map.of("user", user("academic_admin"))); Res r = new Res();
            check(AuthUtils.requireRole(q.build(), r.build(), "teacher", "academic_admin") != null, "denied");
        });
        test("user with null role is denied (no NPE)", () -> {
            Req q = new Req(); q.sessionAttrs = new HashMap<>(Map.of("user", user(null))); Res r = new Res();
            check(AuthUtils.requireRole(q.build(), r.build(), "teacher") == null, "allowed");
        });

        // ===== CsrfFilter =====
        section("CsrfFilter");
        CsrfFilter csrf = new CsrfFilter();
        test("GET passes and generates token in session", () -> {
            Req q = new Req(); q.sessionAttrs = new HashMap<>(); Res r = new Res();
            csrf.doFilter(q.build(), r.build(), chain());
            check(chainCalled[0], "chain not called");
            check(q.sessionAttrs.get("csrfToken") instanceof String s && s.length() >= 40, "no token");
        });
        test("POST without token -> 403", () -> {
            Req q = new Req(); q.method = "POST"; q.sessionAttrs = new HashMap<>(Map.of("csrfToken", "T")); Res r = new Res();
            csrf.doFilter(q.build(), r.build(), chain());
            eq(403, r.error); check(!chainCalled[0], "chain called");
        });
        test("POST with wrong token -> 403", () -> {
            Req q = new Req(); q.method = "POST"; q.sessionAttrs = new HashMap<>(Map.of("csrfToken", "T")); q.params.put("csrf_token", "X"); Res r = new Res();
            csrf.doFilter(q.build(), r.build(), chain());
            eq(403, r.error);
        });
        test("POST with correct token passes", () -> {
            Req q = new Req(); q.method = "POST"; q.sessionAttrs = new HashMap<>(Map.of("csrfToken", "T")); q.params.put("csrf_token", "T"); Res r = new Res();
            csrf.doFilter(q.build(), r.build(), chain());
            check(chainCalled[0] && r.error == null, "blocked");
        });
        test("POST with no session -> 403", () -> {
            Req q = new Req(); q.method = "POST"; q.params.put("csrf_token", "T"); Res r = new Res();
            csrf.doFilter(q.build(), r.build(), chain());
            eq(403, r.error);
        });
        test("POST /LoginServlet bypasses CSRF", () -> {
            Req q = new Req(); q.method = "POST"; q.uri = "/AchievementTracker/LoginServlet"; Res r = new Res();
            csrf.doFilter(q.build(), r.build(), chain());
            check(chainCalled[0], "blocked");
        });
        test("DELETE without token -> 403", () -> {
            Req q = new Req(); q.method = "DELETE"; q.sessionAttrs = new HashMap<>(Map.of("csrfToken", "T")); Res r = new Res();
            csrf.doFilter(q.build(), r.build(), chain());
            eq(403, r.error);
        });
        test("multipart POST without token is rejected (was a CSRF bypass)", () -> {
            Req q = new Req(); q.method = "POST"; q.contentType = "multipart/form-data; boundary=x";
            q.sessionAttrs = new HashMap<>(Map.of("csrfToken", "T")); Res r = new Res();
            csrf.doFilter(q.build(), r.build(), chain());
            check(!chainCalled[0], "multipart POST with NO csrf token was let through");
            eq(403, r.error);
        });
        test("multipart POST with valid csrf_token field passes", () -> {
            Req q = new Req(); q.method = "POST"; q.contentType = "multipart/form-data; boundary=x";
            q.sessionAttrs = new HashMap<>(Map.of("csrfToken", "T")); q.params.put("csrf_token", "T"); Res r = new Res();
            csrf.doFilter(q.build(), r.build(), chain());
            check(chainCalled[0] && r.error == null, "blocked");
        });
        test("X-CSRF-Token header is accepted", () -> {
            Req q = new Req(); q.method = "POST"; q.sessionAttrs = new HashMap<>(Map.of("csrfToken", "T"));
            q.headers.put("X-CSRF-Token", "T"); Res r = new Res();
            csrf.doFilter(q.build(), r.build(), chain());
            check(chainCalled[0], "blocked");
        });
        test("wrong X-CSRF-Token header -> 403", () -> {
            Req q = new Req(); q.method = "POST"; q.sessionAttrs = new HashMap<>(Map.of("csrfToken", "T"));
            q.headers.put("X-CSRF-Token", "X"); Res r = new Res();
            csrf.doFilter(q.build(), r.build(), chain());
            eq(403, r.error);
        });

        // ===== SecurityHeadersFilter =====
        section("SecurityHeadersFilter");
        SecurityHeadersFilter shf = new SecurityHeadersFilter();
        test("sets clickjacking/nosniff/CSP/referrer headers", () -> {
            Req q = new Req(); Res r = new Res();
            shf.doFilter(q.build(), r.build(), chain());
            eq("DENY", r.headers.get("X-Frame-Options"));
            eq("nosniff", r.headers.get("X-Content-Type-Options"));
            check(r.headers.containsKey("Content-Security-Policy"), "no CSP");
            check(r.headers.containsKey("Referrer-Policy"), "no referrer policy");
            check(chainCalled[0], "chain not called");
        });
        test("no HSTS over plain HTTP", () -> {
            Req q = new Req(); Res r = new Res();
            shf.doFilter(q.build(), r.build(), chain());
            check(!r.headers.containsKey("Strict-Transport-Security"), "HSTS on http");
        });
        test("HSTS when behind HTTPS proxy", () -> {
            Req q = new Req(); q.headers.put("X-Forwarded-Proto", "https"); Res r = new Res();
            shf.doFilter(q.build(), r.build(), chain());
            check(r.headers.containsKey("Strict-Transport-Security"), "no HSTS");
        });

        // ===== ServletUtils.jsString =====
        section("ServletUtils.jsString (chart labels in <script>)");
        test("plain text is single-quoted", () -> eq("'Sports'", com.jmsolutionss.utils.ServletUtils.jsString("Sports")));
        test("null becomes empty string literal", () -> eq("''", com.jmsolutionss.utils.ServletUtils.jsString(null)));
        test("quotes and backslashes are escaped", () ->
            eq("'a\\'b\\\"c\\\\'", com.jmsolutionss.utils.ServletUtils.jsString("a'b\"c\\")));
        test("backslash before quote cannot break out", () -> {
            String js = com.jmsolutionss.utils.ServletUtils.jsString("x\\'); alert(1); //");
            eq("'x\\\\\\'); alert(1); //'", js);
        });
        test("</script> cannot close the script block", () -> {
            String js = com.jmsolutionss.utils.ServletUtils.jsString("</script><script>alert(1)</script>");
            check(!js.contains("<") && !js.contains(">"), js);
        });
        test("line breaks and U+2028 are escaped", () ->
            eq("'a\\nb\\rc\\u2028'", com.jmsolutionss.utils.ServletUtils.jsString("a\nb\rc\u2028")));

        // ===== FileEncryptionUtil =====
        section("FileEncryptionUtil (AES-GCM)");
        boolean keySet = System.getenv("ACHIEVEVAULT_ENCRYPTION_KEY") != null;
        test("encrypt -> decrypt round-trip restores bytes", () -> {
            if (!keySet) { skip("ACHIEVEVAULT_ENCRYPTION_KEY not set"); return; }
            byte[] data = new byte[50_000]; new Random(7).nextBytes(data);
            ByteArrayOutputStream enc = new ByteArrayOutputStream();
            FileEncryptionUtil.encryptStream(new ByteArrayInputStream(data), enc);
            ByteArrayOutputStream dec = new ByteArrayOutputStream();
            FileEncryptionUtil.decryptStream(new ByteArrayInputStream(enc.toByteArray()), dec);
            check(Arrays.equals(data, dec.toByteArray()), "mismatch");
            check(enc.size() == data.length + 12 + 16, "unexpected ciphertext size " + enc.size());
        });
        test("ciphertext differs per call (random IV)", () -> {
            if (!keySet) { skip("key not set"); return; }
            ByteArrayOutputStream a = new ByteArrayOutputStream(), b = new ByteArrayOutputStream();
            FileEncryptionUtil.encryptStream(new ByteArrayInputStream("hello".getBytes()), a);
            FileEncryptionUtil.encryptStream(new ByteArrayInputStream("hello".getBytes()), b);
            check(!Arrays.equals(a.toByteArray(), b.toByteArray()), "same ciphertext");
        });
        test("tampered ciphertext is rejected (GCM auth)", () -> {
            if (!keySet) { skip("key not set"); return; }
            ByteArrayOutputStream enc = new ByteArrayOutputStream();
            FileEncryptionUtil.encryptStream(new ByteArrayInputStream("certificate-bytes".getBytes()), enc);
            byte[] c = enc.toByteArray(); c[c.length - 20] ^= 1;
            boolean threw = false;
            try { FileEncryptionUtil.decryptStream(new ByteArrayInputStream(c), new ByteArrayOutputStream()); }
            catch (Exception e) { threw = true; }
            check(threw, "tampered data decrypted without error");
        });
        test("too-short input -> exception", () -> {
            if (!keySet) { skip("key not set"); return; }
            boolean threw = false;
            try { FileEncryptionUtil.decryptStream(new ByteArrayInputStream(new byte[5]), new ByteArrayOutputStream()); }
            catch (Exception e) { threw = true; }
            check(threw, "no exception");
        });

        finish();
    }
}
