// Unit tests for Baytar's code emails (Arabic first, then English). Run with
//   deno test supabase/functions/_shared/

import { assert, assertEquals } from "jsr:@std/assert@1";
import { authEmail, CODE_ACTIONS, escapeHtml } from "./email_templates.ts";

const ARABIC = /[؀-ۿ]/;
const LATIN = /[A-Za-z]/;

/** The visible text of every element marked with this direction and language (tags removed). */
function blocks(html: string, dir: string, lang: string): string[] {
  const re = new RegExp(`<(td|p) dir="${dir}" lang="${lang}"[^>]*>([\\s\\S]*?)</\\1>`, "g");
  return [...html.matchAll(re)].map((m) => m[2].replace(/<[^>]+>/g, "").trim());
}

Deno.test("the sign-up email is in Baytar's colours, with the code large, Arabic first", () => {
  const m = authEmail("signup", "482913")!;
  assertEquals(m.subject, "رمز تفعيل حسابك في بيطار · Your Baytar activation code");
  assert(m.html.includes('<html lang="ar" dir="rtl">'));
  for (const colour of ["#0E2A25", "#15803D", "#F4EEE2"]) assert(m.html.includes(colour), colour);
  assert(/font-size:34px[^>]*>482913</.test(m.html), "the code is the big element");
  assert(/<div dir="ltr"[^>]*>482913</.test(m.html), "the digits read left to right inside the Arabic text");
  assert(!m.html.includes("<img"), "text only: nothing depends on images loading");
});

Deno.test("one email carries both languages: the Arabic part, then the code, then the English part", () => {
  const m = authEmail("signup", "482913")!;
  const order = [
    "مرحباً بك في بيطار",
    "لتفعيل حسابك، أدخل هذا الرمز في تطبيق بيطار:",
    "482913",
    "الرمز صالح لمدة 10 دقائق ولمرة واحدة فقط.",
    "Welcome to Baytar",
    "To activate your account, enter the code above in the Baytar app.",
    "The code expires in 10 minutes and works only once.",
  ];
  // The visible HTML starts at the first table, after the hidden inbox preview line.
  for (const [name, body] of [["html", m.html.slice(m.html.indexOf("<table"))], ["text", m.text]]) {
    const at = order.map((line) => body.indexOf(line));
    assert(at.every((i) => i >= 0), `${name}: every line is there`);
    assertEquals([...at].sort((a, b) => a - b), at, `${name}: Arabic first, then the code, then English`);
  }
});

Deno.test("the Arabic part is marked right to left and the English part left to right", () => {
  const m = authEmail("signup", "482913")!;
  assert(/<td dir="rtl" lang="ar"[^>]*text-align:right[^>]*>\s*<h1[^>]*>مرحباً بك في بيطار</.test(m.html));
  assert(/<td dir="ltr" lang="en"[^>]*text-align:left[^>]*>\s*<h2[^>]*>Welcome to Baytar</.test(m.html));
  const firstEnglish = m.html.indexOf('dir="ltr" lang="en"');
  assert(m.html.indexOf('dir="rtl" lang="ar"') < firstEnglish, "the Arabic part comes first");
});

Deno.test("every code email: subject in both languages, both parts marked, the code in each form", () => {
  for (const action of ["signup", "recovery", "magiclink", "email", "invite", "email_change", "reauthentication"]) {
    assert(CODE_ACTIONS.includes(action), action);
    const m = authEmail(action, "123456")!;

    const [ar, en, ...rest] = m.subject.split(" · ");
    assertEquals(rest, [], `${action}: subject is "<Arabic> · <English>"`);
    assert(ARABIC.test(ar) && !LATIN.test(ar), `${action}: subject starts in Arabic`);
    assert(LATIN.test(en) && !ARABIC.test(en), `${action}: subject ends in English`);
    assert(m.html.includes(`<title>${escapeHtml(m.subject)}</title>`), `${action}: title is the subject`);

    const arabic = blocks(m.html, "rtl", "ar");
    const english = blocks(m.html, "ltr", "en");
    assertEquals(arabic.length, 3, `${action}: intro, notes and footer in Arabic`);
    assertEquals(english.length, 2, `${action}: message and footer in English`);
    for (const b of arabic) assert(ARABIC.test(b) && !LATIN.test(b), `${action}: Arabic block is Arabic only`);
    for (const b of english) assert(LATIN.test(b) && !ARABIC.test(b), `${action}: English block is English only`);
    assert(english[0].includes("the code above"), `${action}: the English part points to the code`);

    assert(m.html.includes("123456") && m.text.includes("123456"), action);
    const divider = m.text.indexOf("----------");
    assert(ARABIC.test(m.text.slice(0, divider)), `${action}: text starts with the Arabic part`);
    assert(!ARABIC.test(m.text.slice(divider).split("\n\n")[1]), `${action}: then the English part`);
  }
  assertEquals(authEmail("password_changed_notification", "123456"), null);
  assertEquals(authEmail("toString", "123456"), null);
  assertEquals(authEmail("__proto__", "123456"), null);
});

Deno.test("the plain-text part carries the code once and the limits in both languages", () => {
  const m = authEmail("recovery", "007341")!;
  assert(m.text.includes("007341"));
  assert(m.text.includes("10 دقائق"));
  assert(m.text.includes("10 minutes"));
  assert(m.text.indexOf("10 دقائق") < m.text.indexOf("10 minutes"));
  // The class-demo inbox shows the first 6-digit number of the text, so it must be the code.
  assertEquals(m.text.match(/\b\d{6}\b/g), ["007341"]);
});

Deno.test("text placed in the HTML is escaped", () => {
  assertEquals(escapeHtml(`<b a="1">&'`), "&lt;b a=&quot;1&quot;&gt;&amp;&#39;");
  assert(!authEmail("signup", "<script>")!.html.includes("<script>"));
  assert(authEmail("signup", "123456")!.html.includes("If you didn&#39;t create a Baytar account"));
});
