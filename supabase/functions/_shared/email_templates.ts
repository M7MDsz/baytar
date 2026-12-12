// Baytar's emails: one message in two languages, the Arabic part first (right to left) and then the English part (left
// to right), with the 6-digit code shown once, large, under the Arabic intro. HTML plus a plain-text part, both
// bilingual. The subject carries both languages: "<Arabic> · <English>".
// Text only, no images: mail apps often hide images, and a missing logo would leave a hole in the message.
// Colours from the app: juniper #0E2A25, emerald #15803D, sand #F4EEE2.

export type Email = { subject: string; text: string; html: string };

type Copy = { subject: string; heading: string; intro: string; validity: string; ignore: string };
/** One message in both languages. The English intro points to "the code above", which the Arabic part shows. */
type Bilingual = { ar: Copy; en: Copy };

/** The codes last 10 minutes (auth otp_expiry = 600) and work once. */
const VALIDITY = {
  ar: "الرمز صالح لمدة 10 دقائق ولمرة واحدة فقط.",
  en: "The code expires in 10 minutes and works only once.",
};

/** One entry per Supabase Auth email that carries a code (email_action_type). */
const COPY: Record<string, Bilingual> = {
  signup: {
    ar: {
      subject: "رمز تفعيل حسابك في بيطار",
      heading: "مرحباً بك في بيطار",
      intro: "لتفعيل حسابك، أدخل هذا الرمز في تطبيق بيطار:",
      validity: VALIDITY.ar,
      ignore: "إذا لم تنشئ حساباً في بيطار فتجاهل هذه الرسالة.",
    },
    en: {
      subject: "Your Baytar activation code",
      heading: "Welcome to Baytar",
      intro: "To activate your account, enter the code above in the Baytar app.",
      validity: VALIDITY.en,
      ignore: "If you didn't create a Baytar account, you can ignore this email.",
    },
  },
  recovery: {
    ar: {
      subject: "رمز إعادة تعيين كلمة المرور في بيطار",
      heading: "إعادة تعيين كلمة المرور",
      intro: "لإعادة تعيين كلمة المرور، أدخل هذا الرمز في تطبيق بيطار:",
      validity: VALIDITY.ar,
      ignore: "إذا لم تطلب إعادة التعيين فتجاهل هذه الرسالة، ولن تتغير كلمة المرور.",
    },
    en: {
      subject: "Your Baytar password reset code",
      heading: "Reset your password",
      intro: "To reset your password, enter the code above in the Baytar app.",
      validity: VALIDITY.en,
      ignore: "If you didn't ask for a reset, you can ignore this email. Your password won't change.",
    },
  },
  magiclink: {
    ar: {
      subject: "رمز الدخول إلى بيطار",
      heading: "رمز الدخول",
      intro: "لتسجيل الدخول، أدخل هذا الرمز في تطبيق بيطار:",
      validity: VALIDITY.ar,
      ignore: "إذا لم تحاول تسجيل الدخول فتجاهل هذه الرسالة.",
    },
    en: {
      subject: "Your Baytar sign-in code",
      heading: "Your sign-in code",
      intro: "To sign in, enter the code above in the Baytar app.",
      validity: VALIDITY.en,
      ignore: "If you didn't try to sign in, you can ignore this email.",
    },
  },
  invite: {
    ar: {
      subject: "دعوة للانضمام إلى بيطار",
      heading: "دعوة إلى بيطار",
      intro: "وصلتك دعوة لإنشاء حساب في بيطار. لقبولها، أدخل هذا الرمز في التطبيق:",
      validity: VALIDITY.ar,
      ignore: "إذا لم تتوقع هذه الدعوة فتجاهل هذه الرسالة.",
    },
    en: {
      subject: "You're invited to join Baytar",
      heading: "You're invited to Baytar",
      intro: "You've been invited to create a Baytar account. To accept, enter the code above in the app.",
      validity: VALIDITY.en,
      ignore: "If you weren't expecting this invitation, you can ignore this email.",
    },
  },
  email_change: {
    ar: {
      subject: "تأكيد تغيير البريد الإلكتروني في بيطار",
      heading: "تأكيد البريد الإلكتروني",
      intro: "لتأكيد تغيير بريدك الإلكتروني في بيطار، أدخل هذا الرمز في التطبيق:",
      validity: VALIDITY.ar,
      ignore: "إذا لم تطلب تغيير البريد فتجاهل هذه الرسالة، ولن يتغير بريدك.",
    },
    en: {
      subject: "Confirm your Baytar email change",
      heading: "Confirm your email",
      intro: "To confirm the change to your email address on Baytar, enter the code above in the app.",
      validity: VALIDITY.en,
      ignore: "If you didn't ask to change your email, you can ignore this email. Your email won't change.",
    },
  },
  reauthentication: {
    ar: {
      subject: "رمز التحقق من هويتك في بيطار",
      heading: "تأكيد هويتك",
      intro: "لتأكيد العملية، أدخل هذا الرمز في تطبيق بيطار:",
      validity: VALIDITY.ar,
      ignore: "إذا لم تطلب ذلك فتجاهل هذه الرسالة، ويُستحسن أن تغيّر كلمة المرور.",
    },
    en: {
      subject: "Your Baytar verification code",
      heading: "Confirm it's you",
      intro: "To confirm this action, enter the code above in the Baytar app.",
      validity: VALIDITY.en,
      ignore: "If you didn't ask for this, you can ignore this email, but it's a good idea to change your password.",
    },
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
const FONT_EN = "'Segoe UI', Arial, Helvetica, sans-serif";
const FOOTER = {
  ar: "بيطار · استشارات بيطرية عن بُعد. هذه رسالة آلية، لا حاجة للرد عليها.",
  en: "Baytar · Online veterinary consultations. This is an automated email, so there's no need to reply.",
};

/** The message for one code: Arabic part, the code, then the English part. */
export function codeEmail(copy: Bilingual, code: string): Email {
  const { ar, en } = copy;
  const subject = `${ar.subject} · ${en.subject}`;
  const e = escapeHtml;
  // The code appears once, so the first (and only) 6-digit number of the text is the code (the class-demo inbox
  // relies on it).
  const text = [
    "بيطار · Baytar",
    "",
    ar.heading,
    ar.intro,
    "",
    code,
    "",
    ar.validity,
    ar.ignore,
    "",
    "----------",
    "",
    en.heading,
    en.intro,
    en.validity,
    en.ignore,
    "",
    FOOTER.ar,
    FOOTER.en,
  ].join("\n");
  const html = `<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light">
<title>${e(subject)}</title>
</head>
<body style="margin:0;padding:0;background-color:#F4EEE2;">
<div style="display:none;max-height:0;overflow:hidden;opacity:0;color:#F4EEE2;">${e(ar.heading)}: ${e(code)} · ${
    e(en.heading)
  }</div>
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="background-color:#F4EEE2;">
<tr><td align="center" style="padding:32px 16px;">
<table role="presentation" dir="rtl" width="100%" cellpadding="0" cellspacing="0" border="0" style="max-width:520px;background-color:#FFFFFF;border:1px solid #E4D9C3;border-radius:16px;">
<tr><td style="background-color:#0E2A25;border-radius:15px 15px 0 0;padding:20px 28px;text-align:right;font-family:${FONT};">
<span lang="ar" style="font-size:24px;font-weight:bold;color:#FFFFFF;">بيطار</span>
<span lang="en" style="font-family:Arial, sans-serif;font-size:12px;letter-spacing:2px;color:#8FC3A4;padding-right:8px;">BAYTAR</span>
</td></tr>
<tr><td dir="rtl" lang="ar" style="padding:30px 28px 6px;text-align:right;font-family:${FONT};color:#0E2A25;">
<h1 style="margin:0 0 10px;font-size:22px;line-height:1.5;font-weight:bold;color:#0E2A25;">${e(ar.heading)}</h1>
<p style="margin:0;font-size:16px;line-height:1.8;color:#30463F;">${e(ar.intro)}</p>
</td></tr>
<tr><td align="center" style="padding:22px 28px;">
<div dir="ltr" style="display:inline-block;background-color:#F4EEE2;border:2px solid #15803D;border-radius:12px;padding:14px 18px 14px 28px;font-family:'Courier New', Courier, monospace;font-size:34px;line-height:1.2;font-weight:bold;letter-spacing:10px;color:#0E2A25;-webkit-user-select:all;user-select:all;">${
    e(code)
  }</div>
</td></tr>
<tr><td dir="rtl" lang="ar" style="padding:0 28px 24px;text-align:right;font-family:${FONT};">
<p style="margin:0 0 6px;font-size:14px;line-height:1.8;font-weight:bold;color:#15803D;">${e(ar.validity)}</p>
<p style="margin:0;font-size:14px;line-height:1.8;color:#5A6A64;">${e(ar.ignore)}</p>
</td></tr>
<tr><td style="padding:0 28px;"><div style="height:1px;line-height:1px;font-size:1px;background-color:#EDE4D3;">&nbsp;</div></td></tr>
<tr><td dir="ltr" lang="en" style="padding:24px 28px 28px;text-align:left;font-family:${FONT_EN};color:#0E2A25;">
<h2 style="margin:0 0 8px;font-size:20px;line-height:1.4;font-weight:bold;color:#0E2A25;">${e(en.heading)}</h2>
<p style="margin:0 0 14px;font-size:16px;line-height:1.6;color:#30463F;">${e(en.intro)}</p>
<p style="margin:0 0 6px;font-size:14px;line-height:1.6;font-weight:bold;color:#15803D;">${e(en.validity)}</p>
<p style="margin:0;font-size:14px;line-height:1.6;color:#5A6A64;">${e(en.ignore)}</p>
</td></tr>
<tr><td style="padding:14px 28px;background-color:#FAF6EE;border-top:1px solid #EDE4D3;border-radius:0 0 15px 15px;font-size:12px;line-height:1.7;color:#7A857F;">
<p dir="rtl" lang="ar" style="margin:0;text-align:right;font-family:${FONT};">${e(FOOTER.ar)}</p>
<p dir="ltr" lang="en" style="margin:4px 0 0;text-align:left;font-family:${FONT_EN};">${e(FOOTER.en)}</p>
</td></tr>
</table>
</td></tr>
</table>
</body>
</html>`;
  return { subject, text, html };
}

/** The bilingual message (Arabic, then English) for a Supabase Auth email with its code, or null for other emails. */
export function authEmail(action: string, code: string): Email | null {
  const copy = Object.hasOwn(COPY, action) ? COPY[action] : undefined;
  return copy ? codeEmail(copy, code) : null;
}
