import { assertEquals } from "jsr:@std/assert@1";
import { MAX_WRONG_CODES, normalCode, normalEmail, passwordProblem, resetMessage, waitSeconds } from "./rules.ts";

Deno.test("emails are trimmed and lower-cased; anything else is refused", () => {
  assertEquals(normalEmail("  Owner.Demo@Example.COM "), "owner.demo@example.com");
  assertEquals(normalEmail("not-an-email"), null);
  assertEquals(normalEmail(42), null);
});

Deno.test("one code request a minute", () => {
  const now = new Date("2026-12-05T10:00:00Z");
  assertEquals(waitSeconds(null, now), 0);
  assertEquals(waitSeconds("2026-12-05T09:59:30Z", now), 30);
  assertEquals(waitSeconds("2026-12-05T09:59:00Z", now), 0);
});

Deno.test("the new password follows the sign-up rule", () => {
  assertEquals(passwordProblem("short1"), "weak_password");
  assertEquals(passwordProblem("onlyletters"), "weak_password");
  assertEquals(passwordProblem("12345678"), "weak_password");
  assertEquals(passwordProblem("Baytar2027"), null);
  assertEquals(passwordProblem("بيطار2027x"), null);
});

Deno.test("codes accept spaces and Arabic digits", () => {
  assertEquals(normalCode("123 456"), "123456");
  assertEquals(normalCode("١٢٣٤٥٦"), "123456");
  assertEquals(normalCode("12345"), null);
  assertEquals(normalCode(null), null);
});

Deno.test("the message carries the code and its limits in Arabic, then English, as HTML and plain text", () => {
  const m = resetMessage("654321");
  assertEquals(m.subject, "رمز إعادة تعيين كلمة المرور في بيطار · Your Baytar password reset code");
  assertEquals(m.text.includes("654321"), true);
  assertEquals(m.text.includes("10 دقائق"), true);
  assertEquals(m.text.includes("10 minutes"), true);
  assertEquals(m.text.indexOf("إعادة تعيين كلمة المرور") < m.text.indexOf("Reset your password"), true);
  assertEquals(m.html.includes("654321"), true);
  assertEquals(m.html.includes('dir="rtl" lang="ar"'), true);
  assertEquals(m.html.includes('dir="ltr" lang="en"'), true);
  assertEquals(MAX_WRONG_CODES, 5);
});
