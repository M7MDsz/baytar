// Unit tests for Baytar's Arabic emails. Run with
//   deno test supabase/functions/_shared/

import { assert, assertEquals } from "jsr:@std/assert@1";
import { authEmail, CODE_ACTIONS, escapeHtml } from "./email_templates.ts";

Deno.test("the sign-up email is Arabic, right to left, in Baytar's colours, with the code large", () => {
  const m = authEmail("signup", "482913")!;
  assertEquals(m.subject, "رمز تفعيل حسابك في بيطار");
  assert(m.html.includes('<html lang="ar" dir="rtl">'));
  for (const colour of ["#0E2A25", "#15803D", "#F4EEE2"]) assert(m.html.includes(colour), colour);
  assert(/font-size:34px[^>]*>482913</.test(m.html), "the code is the big element");
  assert(m.html.includes('dir="ltr"'), "the digits read left to right inside the Arabic text");
  assert(!m.html.includes("<img"), "text only: nothing depends on images loading");
});

Deno.test("the plain-text part carries the same code and the limits", () => {
  const m = authEmail("recovery", "007341")!;
  assert(m.text.includes("007341"));
  assert(m.text.includes("10 دقائق"));
  // The class-demo inbox shows the first 6-digit number of the text, so it must be the code.
  assertEquals(m.text.match(/\b\d{6}\b/g), ["007341"]);
});

Deno.test("every Auth email with a code has an Arabic message; notifications and odd names do not", () => {
  for (const action of ["signup", "recovery", "magiclink", "email", "invite", "email_change", "reauthentication"]) {
    assert(CODE_ACTIONS.includes(action), action);
    const m = authEmail(action, "123456")!;
    assert(/[؀-ۿ]/.test(m.subject), `${action} subject is Arabic`);
    assert(m.html.includes("123456") && m.text.includes("123456"), action);
  }
  assertEquals(authEmail("password_changed_notification", "123456"), null);
  assertEquals(authEmail("toString", "123456"), null);
  assertEquals(authEmail("__proto__", "123456"), null);
});

Deno.test("text placed in the HTML is escaped", () => {
  assertEquals(escapeHtml(`<b a="1">&'`), "&lt;b a=&quot;1&quot;&gt;&amp;&#39;");
  assert(!authEmail("signup", "<script>")!.html.includes("<script>"));
});
