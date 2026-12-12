part of '../l10n.dart';

/// The admin's license verification (US-32): pending vet registrations and the review page.
class AdminStrings extends _Strings {
  const AdminStrings(super.isEnglish);

  // Errors from the database.
  String get errorReasonRequired => _t('اكتب سبب الرفض.', 'Write the reason for rejection.');
  String get errorNotPending => _t('تم البت في هذا الطلب مسبقاً.', 'This request has already been decided.');
  String get errorForbidden => _t('هذه الصفحة للمشرفين فقط.', 'This page is for admins only.');

  // Pending requests.
  String get pendingTitle => _t('طلبات التحقق', 'Verification requests');
  String get noPending => _t('لا توجد طلبات بانتظار التحقق.', 'No requests are waiting for verification.');
  String pendingSubtitle(String licenseNumber, String sentAt) =>
      _t('ترخيص $licenseNumber\nأُرسل $sentAt', 'License $licenseNumber\nSent $sentAt');

  // Review page.
  String get reviewTitle => _t('مراجعة الترخيص', 'License review');
  String get noLongerPending =>
      _t('هذا الطلب لم يعد بانتظار التحقق.', 'This request is no longer waiting for verification.');
  String get approveTitle => _t('قبول الطبيب', 'Approve vet');
  String get approveMessage =>
      _t('سيظهر الطبيب للملاك ويمكنه نشر المواعيد.', 'The vet will be shown to owners and can publish time slots.');
  String get approve => _t('قبول', 'Approve');
  String get approved => _t('تم توثيق الطبيب', 'Vet verified');
  String get rejected => _t('تم رفض الطلب وإشعار الطبيب', 'Request rejected. The vet has been notified.');
  String get name => _t('الاسم', 'Name');
  String get email => _t('البريد', 'Email');
  String get mobile => _t('الجوال', 'Mobile');
  String get licenseNumber => _t('رقم الترخيص', 'License number');
  String get expiresOn => _t('ينتهي في', 'Expires on');
  String get specialties => _t('التخصصات', 'Specialties');
  String get animals => _t('الحيوانات', 'Animals');
  String get languages => _t('اللغات', 'Languages');
  String get bio => _t('نبذة', 'About');
  String get licenseFile => _t('ملف الترخيص', 'License file');
  String get openPdf => _t('فتح ملف PDF', 'Open PDF');
  String get approveAndVerify => _t('قبول وتوثيق', 'Approve and verify');
  String get reject => _t('رفض', 'Reject');

  // Rejection reason dialog.
  String get rejectionReason => _t('سبب الرفض', 'Reason for rejection');
  String get rejectionHint => _t('مثال: صورة الترخيص غير واضحة', "For example: the license image isn't clear");
}
