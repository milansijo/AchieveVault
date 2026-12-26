import java.util.ArrayList;
import java.util.List;
import java.util.Objects;

/** Minimal test runner shared by UnitTests and IntegrationTests. */
public class TestBase {
    interface Body { void run() throws Exception; }

    static int passed = 0, failed = 0, skipped = 0;
    static final List<String> failures = new ArrayList<>();
    static boolean skipFlag;

    static void section(String name) { System.out.println("\n== " + name + " =="); }

    static void test(String name, Body body) {
        skipFlag = false;
        try {
            body.run();
            if (skipFlag) { skipped++; System.out.println("  SKIP  " + name); }
            else { passed++; System.out.println("  PASS  " + name); }
        } catch (Throwable t) {
            failed++;
            String msg = t.getClass().getSimpleName() + ": " + t.getMessage();
            failures.add(name + " -> " + msg);
            System.out.println("  FAIL  " + name + "\n        " + msg);
        }
    }

    static void skip(String why) { skipFlag = true; System.out.println("        (skipped: " + why + ")"); }

    static void check(boolean cond, String msg) { if (!cond) throw new AssertionError(msg); }

    static void eq(Object expected, Object actual) {
        if (!Objects.equals(expected, actual)) throw new AssertionError("expected <" + expected + "> but was <" + actual + ">");
    }

    static void finish() {
        System.out.println("\n----------------------------------------");
        System.out.printf("RESULT: %d passed, %d failed, %d skipped%n", passed, failed, skipped);
        failures.forEach(f -> System.out.println("  x " + f));
        System.exit(failed == 0 ? 0 : 1);
    }
}
