part of '../l10n.dart';

/// Treatment notes (US-37): the note card, the section on the consultation and the veterinarian's form.
class TreatmentNotesStrings extends _Strings {
  const TreatmentNotesStrings(super.isEnglish);

  // Medicine fields, in form order.
  String get medicineName => _t('اسم الدواء', 'Medicine name');
  String get dose => _t('الجرعة', 'Dose');
  String get frequency => _t('عدد المرات', 'Frequency');
  String get duration => _t('المدة', 'Duration');

  // Checks before issuing. [missing] is the list of empty fields, already joined.
  String completeMedicine(int number, String missing) =>
      _t('أكمل الدواء $number: $missing.', 'Medicine $number is missing: $missing.');
  String get noteEmpty => _t(
        'اكتب تعليمات العناية أو أضف دواءً واحداً على الأقل.',
        'Write care instructions or add at least one medicine.',
      );

  // Errors from the database.
  String get errorNotResponsibleVet => _t(
        'هذه الاستشارة ليست لك، فلا يمكنك إصدار ملاحظة لها.',
        "This isn't your consultation, so you can't issue a note for it.",
      );
  String get errorNotStarted => _t(
        'تصدر ملاحظة العلاج بعد إجراء الاستشارة.',
        'A treatment note can only be issued after the consultation has taken place.',
      );
  String get errorMedicineIncomplete => _t(
        'أكمل اسم كل دواء وجرعته وعدد مراته ومدته.',
        'Complete the name, dose, frequency and duration of every medicine.',
      );
  String get errorBadCorrection => _t(
        'الملاحظة التي تصححها ليست من هذه الاستشارة.',
        "The note you're correcting isn't from this consultation.",
      );
  String get errorBadMedicines => _t(
        'قائمة الأدوية غير صالحة (الحد ٢٠ دواءً).',
        'The medicine list is not valid (20 medicines at most).',
      );

  // Note card.
  String get note => _t('ملاحظة علاج', 'Treatment note');
  String get noteCorrection => _t('ملاحظة علاج (تصحيح)', 'Treatment note (correction)');
  String issuedAt(String when) => _t('صدرت $when', 'Issued on $when');
  String get correctedPill => _t('صدر تصحيح لها', 'Corrected by a later note');
  String get finalPill => _t('نهائية، لا تُعدّل', "Final, can't be edited");
  String get careInstructions => _t('تعليمات العناية', 'Care instructions');
  String get medicines => _t('الأدوية', 'Medicines');
  String vetAndLicense(String vet, String license) =>
      _t('$vet · ترخيص رقم $license', '$vet · License no. $license');
  String get issueCorrection => _t('إصدار تصحيح', 'Issue a correction');
  String medicineLine(String dose, String frequency, String duration) =>
      _t('$dose · $frequency · لمدة $duration', '$dose · $frequency · for $duration');

  /// «د. سارة القحطاني» / "Dr. …".
  String vetTitle(String name) => _t('د. $name', 'Dr. $name');

  // Section on the consultation.
  String get sectionTitle => _t('ملاحظات العلاج', 'Treatment notes');
  String get noNoteYet => _t(
        'لم تصدر ملاحظة علاج لهذه الاستشارة بعد.',
        'No treatment note has been issued for this consultation yet.',
      );
  String get issueNote => _t('إصدار ملاحظة علاج', 'Issue a treatment note');

  // Form.
  String get correctionTitle => _t('تصحيح ملاحظة العلاج', 'Correct the treatment note');
  String get correctionNotice => _t(
        'تصدر هذه الملاحظة تصحيحاً للسابقة، وتبقى الاثنتان في سجل الاستشارة.',
        'This note is issued as a correction of the earlier one. Both stay in the consultation record.',
      );
  String get summaryHeading => _t('ملخص الحالة، للاطلاع فقط', 'Case summary, for reference only');
  String get summaryNote => _t(
        'لا يُنسخ منه شيء إلى الملاحظة، ولا يقترح الذكاء الاصطناعي أي دواء.',
        'Nothing from it is copied into the note, and the AI suggests no medicines.',
      );
  String get summaryUnavailable => _t(
        'تعذّر عرض الملخص الآن. يمكنك إصدار الملاحظة دونه.',
        "The summary can't be shown right now. You can issue the note without it.",
      );
  String get instructionsHint => _t(
        'مثل: راحة، ماء نظيف، متى تراجع العيادة',
        'For example: rest, clean water, when to visit the clinic',
      );
  String get noMedicines =>
      _t('لا توجد أدوية. أضف دواءً إن وصفت واحداً.', 'No medicines. Add one if you prescribed any.');
  String get addMedicine => _t('إضافة دواء', 'Add medicine');
  String get issue => _t('إصدار الملاحظة', 'Issue note');
  String get confirmTitle => _t('إصدار ملاحظة العلاج؟', 'Issue the treatment note?');
  String get confirmMessage => _t(
        'تصل الملاحظة إلى المالك باسمك ورقم ترخيصك، ولا يمكن تعديلها بعد إصدارها. أي تصحيح يصدر كملاحظة جديدة.',
        "The owner receives the note with your name and license number, and it can't be edited once issued. "
            'Any correction is issued as a new note.',
      );
  String get issued =>
      _t('صدرت ملاحظة العلاج ووصل إشعار للمالك.', 'Treatment note issued. The owner has been notified.');
  String medicineNumber(int number) => _t('الدواء $number', 'Medicine $number');
  String get removeMedicine => _t('حذف الدواء', 'Remove medicine');
  String get requiredField => _t('مطلوب', 'Required');
}
