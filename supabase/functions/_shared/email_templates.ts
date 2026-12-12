// Baytar's emails: Arabic, right to left, with the 6-digit code large in the middle, as HTML plus a plain-text part.
// Text only, no images: mail apps often hide images, and a missing logo would leave a hole in the message.
// Colours from the app: juniper #0E2A25, emerald #15803D, sand #F4EEE2.

export type Email = { subject: string; text: string; html: string };

type Copy = { subject: string; heading: string; intro: string; validity: string; ignore: string };

/** The codes last 10 minutes (auth otp_expiry = 600) and work once. */
const VALIDITY = "الرمز صالح لمدة 10 دقائق ولمرة واحدة فقط.";

/** One entry per Supabase Auth email that carries a code (email_action_type). */
const COPY: Record<string, Copy> = {
  signup: {
    subject: "رمز تفعيل حسابك في بيطار",
    heading: "مرحباً بك في بيطار",
    intro: "لتفعيل حسابك، أدخل هذا الرمز في تطبيق بيطار:",
    validity: VALIDITY,
    ignore: "إذا لم تنشئ حساباً في بيطار فتجاهل هذه الرسالة.",
  },
  recovery: {
    subject: "رمز إعادة تعيين كلمة المرور في بيطار",
    heading: "إعادة تعيين كلمة المرور",
    intro: "لإعادة تعيين كلمة المرور، أدخل هذا الرمز في تطبيق بيطار:",
    validity: VALIDITY,
    ignore: "إذا لم تطلب إعادة التعيين فتجاهل هذه الرسالة، ولن تتغير كلمة المرور.",
  },
  magiclink: {
    subject: "رمز الدخول إلى بيطار",
    heading: "رمز الدخول",
    intro: "لتسجيل الدخول، أدخل هذا الرمز في تطبيق بيطار:",
    validity: VALIDITY,
    ignore: "إذا لم تحاول تسجيل الدخول فتجاهل هذه الرسالة.",
  },
  invite: {
    subject: "دعوة للانضمام إلى بيطار",
    heading: "دعوة إلى بيطار",
    intro: "وصلتك دعوة لإنشاء حساب في بيطار. لقبولها، أدخل هذا الرمز في التطبيق:",
    validity: VALIDITY,
    ignore: "إذا لم تتوقع هذه الدعوة فتجاهل هذه الرسالة.",
  },
  email_change: {
    subject: "تأكيد تغيير البريد الإلكتروني في بيطار",
    heading: "تأكيد البريد الإلكتروني",
    intro: "لتأكيد تغيير بريدك الإلكتروني في بيطار، أدخل هذا الرمز في التطبيق:",
    validity: VALIDITY,
    ignore: "إذا لم تطلب تغيير البريد فتجاهل هذه الرسالة، ولن يتغير بريدك.",
  },
  reauthentication: {
    subject: "رمز التحقق من هويتك في بيطار",
    heading: "تأكيد هويتك",
    intro: "لتأكيد العملية، أدخل هذا الرمز في تطبيق بيطار:",
    validity: VALIDITY,
    ignore: "إذا لم تطلب ذلك فتجاهل هذه الرسالة، ويُستحسن أن تغيّر كلمة المرور.",
  },
};
// A one-time sign-in code is called "email" in some Auth versions; it is the same message as magiclink.
COPY.email = COPY.magiclink;

/** Email action types this module can write. Supabase's notification emails are turned off for Baytar. */
export const CODE_ACTIONS = Object.keys(COPY);

export function escapeHtml(value: string): string {
  return value.replace(
    /[&<>"']/g,
    (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]!,
  );
}

const FONT = "Tahoma, 'Segoe UI', Arial, sans-serif";
const FOOTER = "بيطار · استشارات بيطرية عن بُعد. هذه رسالة آلية، لا حاجة للرد عليها.";

/** The message for one code. */
export function codeEmail(copy: Copy, code: string): Email {
  const e = escapeHtml;
  const text = [
    "بيطار · Baytar",
    "",
    copy.heading,
    copy.intro,
    "",
    code,
    "",
    copy.validity,
    copy.ignore,
    "",
    FOOTER,
  ].join("\n");
  const html = `<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light">
<title>${e(copy.subject)}</title>
</head>
<body style="margin:0;padding:0;background-color:#F4EEE2;">
<div style="display:none;max-height:0;overflow:hidden;opacity:0;color:#F4EEE2;">${e(copy.heading)}: ${e(code)}</div>
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="background-color:#F4EEE2;">
<tr><td align="center" style="padding:32px 16px;">
<table role="presentation" dir="rtl" width="100%" cellpadding="0" cellspacing="0" border="0" style="max-width:520px;background-color:#FFFFFF;border:1px solid #E4D9C3;border-radius:16px;">
<tr><td style="background-color:#0E2A25;border-radius:15px 15px 0 0;padding:20px 28px;text-align:right;font-family:${FONT};">
<span style="font-size:24px;font-weight:bold;color:#FFFFFF;">بيطار</span>
<span style="font-family:Arial, sans-serif;font-size:12px;letter-spacing:2px;color:#8FC3A4;padding-right:8px;">BAYTAR</span>
</td></tr>
<tr><td style="padding:30px 28px 6px;text-align:right;font-family:${FONT};color:#0E2A25;">
<h1 style="margin:0 0 10px;font-size:22px;line-height:1.5;font-weight:bold;color:#0E2A25;">${e(copy.heading)}</h1>
<p style="margin:0;font-size:16px;line-height:1.8;color:#30463F;">${e(copy.intro)}</p>
</td></tr>
<tr><td align="center" style="padding:22px 28px;">
<div dir="ltr" style="display:inline-block;background-color:#F4EEE2;border:2px solid #15803D;border-radius:12px;padding:14px 18px 14px 28px;font-family:'Courier New', Courier, monospace;font-size:34px;line-height:1.2;font-weight:bold;letter-spacing:10px;color:#0E2A25;">${
    e(code)
  }</div>
</td></tr>
<tr><td style="padding:0 28px 28px;text-align:right;font-family:${FONT};">
<p style="margin:0 0 6px;font-size:14px;line-height:1.8;font-weight:bold;color:#15803D;">${e(copy.validity)}</p>
<p style="margin:0;font-size:14px;line-height:1.8;color:#5A6A64;">${e(copy.ignore)}</p>
</td></tr>
<tr><td style="padding:14px 28px;background-color:#FAF6EE;border-top:1px solid #EDE4D3;border-radius:0 0 15px 15px;text-align:right;font-family:${FONT};font-size:12px;line-height:1.7;color:#7A857F;">${
    e(FOOTER)
  }</td></tr>
</table>
</td></tr>
</table>
</body>
</html>`;
  return { subject: copy.subject, text, html };
}

/** The Arabic message for a Supabase Auth email (email_action_type) with its code, or null for other emails. */
export function authEmail(action: string, code: string): Email | null {
  const copy = Object.hasOwn(COPY, action) ? COPY[action] : undefined;
  return copy ? codeEmail(copy, code) : null;
}
