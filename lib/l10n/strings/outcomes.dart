part of '../l10n.dart';

/// The consultation outcome: the owner's read-only view (US-16), the referral card and the veterinarian's form (US-20).
class OutcomesStrings extends _Strings {
  const OutcomesStrings(super.isEnglish);

  // Owner's outcome page.
  String get title => _t('نتيجة الاستشارة', 'Consultation outcome');
  String get vetMissed => _t(
        'لم ينضم الطبيب إلى هذه الاستشارة، فلا نتيجة لها.\nيمكنك حجز موعد جديد من «مواعيدي».',
        "The vet didn't join this consultation, so it has no outcome.\n"
            'You can book a new appointment from the Appointments tab.',
      );
  String get ownerMissed => _t(
        'أُغلقت هذه الاستشارة لأنك لم تنضم إليها، فلا نتيجة لها.\nيمكنك حجز موعد جديد من «مواعيدي».',
        "This consultation was closed because you didn't join it, so it has no outcome.\n"
            'You can book a new appointment from the Appointments tab.',
      );
  String get notSavedYet => _t(
        'لم يحفظ الطبيب نتيجة هذه الاستشارة بعد.\nستصلك النتيجة هنا عند اعتمادها.',
        "The vet hasn't saved the outcome of this consultation yet.\nYou'll see it here once it's approved.",
      );
  String get animal => _t('الحيوان', 'Animal');
  String get caseNumber => _t('رقم الحالة', 'Case number');
  String get consultationDate => _t('تاريخ الاستشارة', 'Consultation date');
  String get vet => _t('الطبيب', 'Vet');
  String get findingsSection => _t('التشخيص والملاحظات', 'Diagnosis and notes');
  String get guidanceSection => _t('توجيهات الطبيب', "Vet's guidance");
  String get notesForYou => _t('ملاحظات لك', 'Notes for you');

  // Referral card.
  String get referralTitle => _t('إحالة لزيارة عيادة', 'Referral to a clinic');
  String get referralReason => _t('السبب', 'Reason');
  String get referralInstructions => _t('التعليمات', 'Instructions');

  // Veterinarian's outcome form.
  String get formTitle => _t('توثيق نتيجة الاستشارة', 'Document the consultation outcome');
  String get approvedNotice => _t('تم اعتماد هذه النتيجة.', 'This outcome is approved.');
  String get findingsField => _t('التشخيص والملاحظات السريرية', 'Diagnosis and clinical notes');
  String get findingsShort => _t('التشخيص', 'The diagnosis');
  String get guidanceField => _t('التوجيهات للمالك', 'Guidance for the owner');
  String get guidanceShort => _t('التوجيهات', 'The guidance');
  String get extraNotesField => _t('ملاحظات إضافية للمالك', 'Additional notes for the owner');
  String get approveOutcome => _t('اعتماد النتيجة', 'Approve outcome');
  String get approveMessage => _t(
        'بعد الاعتماد تظهر النتيجة للمالك ولا يمكن تعديلها.',
        "Once approved, the owner can see the outcome and it can't be edited.",
      );
  String get approve => _t('اعتماد', 'Approve');
  String get saveDraft => _t('حفظ كمسودة', 'Save as draft');
  String get approved => _t('تم اعتماد نتيجة الاستشارة', 'Consultation outcome approved');
  String get draftSaved => _t('تم حفظ المسودة', 'Draft saved');

  // Errors from the database.
  String get errorNotResponsibleVet => _t(
        'فقط الطبيب المسؤول عن الموعد يمكنه اعتماد النتيجة.',
        "Only the appointment's vet can approve the outcome.",
      );
  String get errorNotStarted => _t('لم تبدأ هذه الاستشارة بعد.', "This consultation hasn't started yet.");
  String get errorNotEnded => _t(
        'اعتمد النتيجة بعد إنهاء الاستشارة. يمكنك حفظها كمسودة الآن.',
        'Approve the outcome after the consultation ends. You can save it as a draft now.',
      );
  String get errorFindingsAndGuidance => _t(
        'أدخل التشخيص والتوجيهات قبل الاعتماد.',
        'Enter the diagnosis and the guidance before approving.',
      );
  String get errorAlreadyApproved => _t(
        'تم اعتماد هذه النتيجة مسبقاً ولا يمكن تعديلها.',
        "This outcome is already approved and can't be edited.",
      );
}
