part of '../l10n.dart';

/// The in-app notifications (US-35): the list and the bell.
class NotificationsStrings extends _Strings {
  const NotificationsStrings(super.isEnglish);

  String get pageTitle => _t('الإشعارات', 'Notifications');
  String get loadFailed => _t('تعذر تحميل الإشعارات.', "Couldn't load your notifications.");
  String get empty => _t('لا توجد إشعارات.', 'No notifications yet.');

  // Texts the database stores with each notification (`public.notify` in supabase/migrations), always in Arabic.
  // In English the known ones are translated here; anything else (a vet's own words) is shown as stored.

  /// A stored notification title, in the language in use.
  String title(String stored) {
    if (!isEnglish) return stored;
    const medicineTime = 'موعد دواء ';
    if (stored.startsWith(medicineTime)) return 'Medicine time for ${stored.substring(medicineTime.length)}';
    return _storedTitles[stored] ?? stored;
  }

  /// A stored notification body, in the language in use.
  String body(String stored) {
    if (!isEnglish) return stored;
    const reason = 'سبب الرفض: ';
    if (stored.startsWith(reason)) return 'Reason: ${stored.substring(reason.length)}';
    // «حان وقت <medicine> (<dose>).», the medication reminder.
    final dose = RegExp(r'^حان وقت (.+) \((.*)\)\.$').firstMatch(stored);
    if (dose != null) return 'Time for ${dose.group(1)} (${dose.group(2)}).';
    return _storedBodies[stored] ?? stored;
  }

  static const _storedTitles = {
    'تذكير بموعد': 'Appointment reminder',
    'موعد جديد': 'New appointment',
    'نتيجة الاستشارة جاهزة': 'Consultation outcome ready',
    'تم توثيق حسابك': 'Your account is verified',
    'لم يتم قبول طلب التسجيل': 'Registration not approved',
    'انتهى ترخيصك': 'Your license has expired',
    'تغيير موعد': 'Appointment rescheduled',
    'إلغاء موعد': 'Appointment canceled',
    'طلب معلومات من الطبيب': 'Information request from the vet',
    'رد على طلب معلومات': 'Reply to an information request',
    'إحالة لزيارة عيادة': 'Referral to a clinic',
    'ملاحظة علاج جديدة': 'New treatment note',
    'تصحيح لملاحظة العلاج': 'Treatment note corrected',
    'موعد متابعة': 'Follow-up appointment',
    'استشارة فائتة': 'Missed consultation',
    'لم تنضم إلى الاستشارة': "You didn't join the consultation",
  };

  static const _storedBodies = {
    'استشارتك تبدأ خلال 15 دقيقة.': 'Your consultation starts in 15 minutes.',
    'لديك استشارة تبدأ خلال 15 دقيقة.': 'You have a consultation starting in 15 minutes.',
    'تم حجز موعد جديد معك.': 'A new appointment was booked with you.',
    'اعتمد الطبيب نتيجة استشارتك.': 'The vet approved the outcome of your consultation.',
    'يمكنك الآن نشر مواعيدك واستقبال الاستشارات.': 'You can now publish your time slots and take consultations.',
    'حدّث ترخيصك لتظهر للملاك مرة أخرى.': 'Update your license to appear to owners again.',
    'غيّر المالك موعد استشارة معك.': 'An owner rescheduled a consultation with you.',
    'ألغى المالك موعد استشارة معك.': 'An owner canceled a consultation with you.',
    'رد المالك على طلبك.': 'The owner replied to your request.',
    'أحالك الطبيب لزيارة عيادة بيطرية. افتح الحالة لقراءة التعليمات.':
        'The vet referred you to a veterinary clinic. Open the case to read the instructions.',
    'أصدر الطبيب ملاحظة علاج لاستشارتك. افتحها لتعرف طريقة العناية.':
        'The vet issued a treatment note for your consultation. Open it to see how to care for your animal.',
    'حجز مالك موعد متابعة لاستشارة سابقة معك.': 'An owner booked a follow-up to an earlier consultation with you.',
    'أبلغ المالك أنك لم تنضم إلى الاستشارة في موعدها.':
        "The owner reported that you didn't join the consultation on time.",
    'انتظرك الطبيب ولم تنضم في الموعد. يمكنك حجز موعد جديد للحالة نفسها.':
        "The vet waited, but you didn't join on time. You can book a new appointment for the same case.",
  };
}
