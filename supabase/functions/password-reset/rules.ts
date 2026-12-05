// US-40 rules, kept apart from the request handling so they can be tested on their own (rules_test.ts).

/** One code request per email per minute. */
export const RESEND_SECONDS = 60;
/** After this many wrong codes the email must ask for a new code. */
export const MAX_WRONG_CODES = 5;

const EMAIL = /^[^@\s]+@[^@\s]+\.[^@\s]{2,}$/;

/** The email in lower case, or null when it is not an email address. */
export function normalEmail(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const email = value.trim().toLowerCase();
  return EMAIL.test(email) ? email : null;
}

/** Seconds to wait before another code can be requested; 0 when it can be requested now. */
export function waitSeconds(lastRequest: string | null | undefined, now: Date): number {
  if (!lastRequest) return 0;
  const elapsed = (now.getTime() - new Date(lastRequest).getTime()) / 1000;
  return elapsed >= RESEND_SECONDS ? 0 : Math.ceil(RESEND_SECONDS - elapsed);
}

/** The same rule as sign-up (US-29): at least 8 characters with both letters and digits. Null when it is fine. */
export function passwordProblem(value: unknown): string | null {
  if (typeof value !== "string" || value.length < 8) return "weak_password";
  if (!/[A-Za-z؀-ۿ]/.test(value) || !/\d/.test(value)) return "weak_password";
  return null;
}

/** A 6-digit code, as typed (spaces and Arabic-Indic digits allowed), or null. */
export function normalCode(value: unknown): string | null {
  if (typeof value !== "string" && typeof value !== "number") return null;
  const code = String(value)
    .replace(/\s/g, "")
    .replace(/[٠-٩]/g, (d) => String(d.charCodeAt(0) - 0x0660));
  return /^\d{6}$/.test(code) ? code : null;
}

/** The message the owner receives. */
export function resetMessage(code: string): { subject: string; body: string } {
  return {
    subject: "رمز إعادة تعيين كلمة المرور في بيطار",
    body:
      `رمز إعادة تعيين كلمة المرور: ${code}\n` +
      "الرمز صالح لمدة 10 دقائق ولمرة واحدة فقط.\n" +
      "إذا لم تطلب إعادة التعيين فتجاهل هذه الرسالة، ولن تتغير كلمة المرور.",
  };
}
