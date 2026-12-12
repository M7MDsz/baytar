part of '../l10n.dart';

/// The owner's cases: the list of drafts and sent cases, and the case form with its attachments.
class CasesStrings extends _Strings {
  const CasesStrings(super.isEnglish);

  // Cases list.
  String get drafts => _t('المسودات', 'Drafts');
  String get sent => _t('المرسلة', 'Sent');
  String get newCase => _t('حالة جديدة', 'New case');
  String get noDrafts => _t('لا توجد مسودات.', 'You have no drafts.');
  String get noSentCases => _t('لم ترسل أي حالة بعد.', "You haven't sent any cases yet.");

  // Case form.
  String get editDraft => _t('تعديل المسودة', 'Edit draft');
  String get animalField => _t('الحيوان', 'Animal');
  String get chooseAnimalFirst => _t('اختر الحيوان أولاً', 'Choose the animal first');
  String get addAnimalFirst => _t(
        'أضف ملفاً لحيوانك أولاً من صفحة «حيواناتي».',
        'First add a profile for your animal on the “My animals” page.',
      );
  String get descriptionSection => _t('وصف الحالة', 'Case description');
  String get descriptionHint => _t(
        'اشرح ما يعاني منه حيوانك ومتى بدأت الأعراض',
        "Describe what's wrong with your animal and when the symptoms started",
      );
  String get orRecordVoice => _t('أو سجّل وصفاً صوتياً:', 'Or record a voice description:');
  String get photosAndVideo => _t('صور وفيديو', 'Photos and video');
  String get sendCase => _t('إرسال الحالة', 'Send case');
  String get saveDraft => _t('حفظ كمسودة', 'Save as draft');
  String get correctionSaved => _t('تم حفظ تصحيح النص.', 'Transcript correction saved.');
  String get draftSaved =>
      _t('تم حفظ الحالة كمسودة. يمكنك إكمالها لاحقاً.', 'Case saved as a draft. You can finish it later.');
  String get ok => _t('حسناً', 'OK');

  // Sending a case.
  String get cannotSend => _t('لا يمكن إرسال الحالة', "The case can't be sent yet");
  String completeFirst(List<String> missing) => _t(
        'أكمل ما يلي أولاً:\n• ${missing.join('\n• ')}',
        'Please add the following first:\n• ${missing.join('\n• ')}',
      );
  String get missingAnimal => _t('الحيوان', 'Animal');
  String get missingDescription => _t('وصف الحالة (مكتوب أو صوتي)', 'Case description (written or voice)');
  String get caseSentTitle => _t('تم إرسال الحالة', 'Case sent');
  String caseSentBody(String caseNumber) => _t(
        'رقم الحالة: $caseNumber\nيمكنك الآن حجز موعد مع طبيب بيطري.',
        'Case number: $caseNumber\nYou can now book an appointment with a vet.',
      );
  String get missingDescriptionError =>
      _t('أضف وصفاً مكتوباً أو صوتياً قبل الإرسال.', 'Add a written or voice description before sending.');

  // Photos and videos.
  String get photo => _t('صورة', 'Photo');
  String get video => _t('فيديو', 'Video');

  /// One attachment chip: its kind and its size, e.g. «صورة · 1.2 م.ب» or «صورة · 9 ك.ب».
  String mediaChip(String kind, String size) => '$kind · $size';
  String megabytes(String n) => _t('$n م.ب', '$n MB');
  String kilobytes(String n) => _t('$n ك.ب', '$n KB');
  String get remove => _t('إزالة', 'Remove');
  String get mediaRules => _t(
        'اختياري · JPG أو PNG أو MP4 حتى 3 دقائق · 30 ميجابايت كحد أقصى',
        'Optional · JPG, PNG or MP4 up to 3 minutes · 30 MB max',
      );
  String get unsupportedType => _t(
        'نوع الملف غير مدعوم. الأنواع المدعومة: صور JPG أو PNG، وفيديو MP4.',
        "This file type isn't supported. You can add JPG or PNG photos and MP4 videos.",
      );
  String get fileTooLarge =>
      _t('حجم الملف أكبر من الحد المسموح (30 ميجابايت).', 'The file is larger than the 30 MB limit.');
  String get videoTooLong => _t('مدة الفيديو أطول من 3 دقائق.', 'The video is longer than 3 minutes.');
}
