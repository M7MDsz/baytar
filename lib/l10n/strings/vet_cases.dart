part of '../l10n.dart';

/// The vet's case page, the information request and the referral (US-17, US-18, US-21).
class VetCasesStrings extends _Strings {
  const VetCasesStrings(super.isEnglish);

  // The case page.
  String get title => _t('الحالة', 'Case');
  String get notAssigned => _t(
        'لا يمكنك فتح هذه الحالة لأنها غير مسندة إليك.',
        "You can't open this case because it isn't assigned to you.",
      );
  String get breed => _t('السلالة', 'Breed');
  String get sex => _t('الجنس', 'Sex');
  String get age => _t('العمر', 'Age');
  String get weight => _t('الوزن', 'Weight');
  String get knownConditions => _t('حالات معروفة', 'Known conditions');
  String get allergies => _t('الحساسية', 'Allergies');
  String get appointment => _t('الموعد', 'Appointment');

  /// [kg] is the weight as stored.
  String weightKg(Object kg) => _t('$kg كجم', '$kg kg');
  String get attachments => _t('المرفقات', 'Attachments');
  String get infoRequests => _t('طلبات المعلومات', 'Information requests');
  String get joinConsultation => _t('الانضمام إلى الاستشارة', 'Join consultation');
  String get followUpNotice => _t(
        'موعد متابعة: استشارك المالك في هذه الحالة من قبل.',
        'Follow-up appointment: the owner has consulted you about this case before.',
      );
  String get documentOutcome => _t('توثيق نتيجة الاستشارة', 'Document consultation outcome');
  String get requestMoreInfo => _t('طلب معلومات إضافية', 'Request more information');
  String get needsClinicVisit => _t('يحتاج زيارة عيادة (إحالة)', 'Needs a clinic visit (referral)');

  // The information request sheet.
  String get requestInfoTitle => _t('طلب معلومات من المالك', 'Request information from the owner');
  String get requestInfoHint =>
      _t('مثال: أرسل صورة واضحة للجرح من قريب', 'For example: send a clear close-up photo of the wound');
  String get requestInfoEmpty => _t('اكتب ما تحتاجه من المالك', 'Write what you need from the owner');
  String get sendRequest => _t('إرسال الطلب', 'Send request');

  // The referral.
  String get referralTitle => _t('إحالة لزيارة عيادة', 'Referral for a clinic visit');
  String get referralReason => _t('سبب الإحالة', 'Reason for referral');
  String get enterReferralReason => _t('أدخل سبب الإحالة', 'Enter the reason for the referral');
  String get ownerInstructions => _t('تعليمات للمالك', 'Instructions for the owner');
  String get enterInstructions => _t('أدخل التعليمات', 'Enter the instructions');
  String get saveReferral => _t('حفظ الإحالة', 'Save referral');
  String get referralSaved => _t('تم حفظ الإحالة وإشعار المالك', 'Referral saved. The owner has been notified.');
}
