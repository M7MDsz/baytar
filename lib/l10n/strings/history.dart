part of '../l10n.dart';

/// An animal's consultation history and a past consultation record (US-22, US-23).
class HistoryStrings extends _Strings {
  const HistoryStrings(super.isEnglish);

  // History page.
  String get medicalHistory => _t('السجل الطبي', 'Medical history');
  String historyOf(String name) => _t('سجل $name', "$name's history");
  String noConsultationsFor(String name) => _t(
        'لا توجد استشارات سابقة في سجل $name.\n'
            'بعد كل استشارة ستجد هنا تاريخها والطبيب ونتيجتها.',
        '$name has no past consultations yet.\n'
            "After each consultation, you'll find its date, the vet and the outcome here.",
      );
  String get newCase => _t('حالة جديدة', 'New case');
  String get newestFirst => _t('الاستشارات · الأحدث أولاً', 'Consultations · newest first');

  /// «استشارة واحدة», «استشارتان», «3 استشارات», «11 استشارة».
  String consultationCount(int n) => isEnglish
      ? switch (n) { 0 => 'No consultations yet', 1 => '1 consultation', _ => '$n consultations' }
      : switch (n) {
          0 => 'لا توجد استشارات بعد',
          1 => 'استشارة واحدة',
          2 => 'استشارتان',
          _ when n % 100 >= 3 && n % 100 <= 10 => '$n استشارات',
          _ => '$n استشارة',
        };

  // Outcome pill.
  String get outcomeApproved => _t('النتيجة معتمدة', 'Outcome approved');
  String get outcomePending => _t('بانتظار النتيجة', 'Awaiting outcome');

  // The vet's name with the doctor title.
  String get theVet => _t('الطبيب', 'Vet');
  String drName(String name) => _t('د. $name', 'Dr. $name');

  // Consultation record.
  String get recordTitle => _t('سجل الاستشارة', 'Consultation record');
  String get caseDescription => _t('وصف الحالة', 'Case description');
  String get noWrittenDescription => _t('لا يوجد وصف مكتوب.', 'No written description.');
  String get voiceDescriptionAttached => _t('أُرفق وصف صوتي', 'Voice description attached');
  String get diagnosisAndNotes => _t('التشخيص والملاحظات', 'Diagnosis and notes');
  String get vetGuidance => _t('توجيهات الطبيب', "The vet's guidance");
  String get notesForYou => _t('ملاحظات لك', 'Notes for you');
  String approvedOn(String day) => _t('اعتمد الطبيب النتيجة يوم $day', 'The vet approved the outcome on $day');
  String get outcomeNotApprovedYet => _t(
        'لم يعتمد الطبيب نتيجة هذه الاستشارة بعد. ستظهر هنا عند اعتمادها.',
        "The vet hasn't approved the outcome of this consultation yet. It will appear here once approved.",
      );

  // Errors from the history functions.
  String get animalNotFound => _t('لم نجد هذا الحيوان في حسابك.', "We couldn't find this animal in your account.");
  String get recordNotFound => _t('لم نجد هذه الاستشارة في سجلك.', "We couldn't find this consultation in your history.");
}
