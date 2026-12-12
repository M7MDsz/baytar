part of '../l10n.dart';

/// The AI case summary for the vet: the card, its review (accept, disregard), the editor and their messages.
/// The summary's values and the owner's quotes come from the server and are shown as they are.
class SummaryStrings extends _Strings {
  const SummaryStrings(super.isEnglish);

  // Summary fields.
  String get chiefComplaint => _t('الشكوى الرئيسية', 'Chief complaint');
  String get duration => _t('المدة', 'Duration');
  String get onset => _t('البداية', 'Onset');
  String get affectedArea => _t('المنطقة المصابة', 'Affected area');
  String get symptoms => _t('الأعراض', 'Symptoms');

  /// The owner's words a summary item came from.
  String quoted(String quote) => _t('«$quote»', '“$quote”');

  // Summary card.
  String get cardTitle => _t('ملخص بالذكاء الاصطناعي · استرشادي', 'AI summary · advisory');
  String get cardSubtitle => _t('مرتّب من كلام المالك فقط', "Organized from the owner's words only");
  String get notADiagnosis => _t('ليس تشخيصاً', 'Not a diagnosis');

  // States without a summary to show.
  String get contentUnreadable => _t(
        'تعذّر عرض محتوى الملخص. اعتمد على وصف المالك الأصلي.',
        "The summary couldn't be shown. Rely on the owner's original description.",
      );
  String get generating => _t('جارٍ إعداد الملخص…', 'Preparing the summary…');
  String get notGenerated => _t(
        'تعذّر إنشاء ملخص: الوصف لا يذكر أعراضاً',
        "No summary was created: the description doesn't mention any symptoms",
      );
  String get failed => _t(
        'تعذّر إنشاء الملخص هذه المرة. اعتمد على وصف المالك الأصلي.',
        "The summary couldn't be created this time. Rely on the owner's original description.",
      );
  String get disregardedHidden => _t(
        'تم تجاهل هذا الملخص فلا يُعرض. اعتمد على وصف المالك الأصلي.',
        "This summary was disregarded, so it isn't shown. Rely on the owner's original description.",
      );
  String get noSummary => _t(
        'لا يوجد ملخص بالذكاء الاصطناعي لهذه الحالة. اعتمد على وصف المالك الأصلي.',
        "This case has no AI summary. Rely on the owner's original description.",
      );

  // Review status pills.
  String get awaitingYourReview => _t('بانتظار مراجعتك', 'Awaiting your review');
  String get editedAwaitingDecision => _t('عدّله الطبيب · بانتظار القرار', 'Edited by the vet · awaiting decision');
  String get accepted => _t('مقبول', 'Accepted');
  String get disregarded => _t('تم تجاهله', 'Disregarded');

  // Who decided or edited, and when. [who] is [doctor] or [theVet].
  String get theVet => _t('الطبيب', 'the vet');
  String doctor(String name) => _t('د. $name', 'Dr. $name');
  String acceptedBy(String who) => _t('قبله $who', 'Accepted by $who');
  String disregardedBy(String who) => _t('تجاهله $who', 'Disregarded by $who');
  String editedBy(String who) => _t('عدّله $who', 'Edited by $who');
  String get originallyFromAi => _t('الأصل من الذكاء الاصطناعي', 'Originally from the AI');

  // Comparison and decision panel.
  String get originalDescription => _t('وصف المالك الأصلي', "Owner's original description");
  String get asSentByOwner => _t('كما أرسله المالك، دون تعديل', 'As the owner sent it, unedited');
  String get noWrittenDescription => _t('لا يوجد وصف مكتوب.', 'No written description.');
  String get transcript => _t('نص التسجيل', 'Transcript');
  String get noTranscript => _t(
        'لا يوجد نص لهذا التسجيل. استمع إلى التسجيل الصوتي.',
        'This recording has no transcript. Listen to the voice recording.',
      );
  String get loading => _t('جارٍ تحميل الملخص…', 'Loading the summary…');
  String get editSummary => _t('تعديل الملخص', 'Edit summary');
  String get editAgain => _t('تعديل الملخص مرة أخرى', 'Edit summary again');
  String get acceptButton => _t('قبول الملخص', 'Accept');
  String get disregardButton => _t('تجاهل الملخص', 'Disregard');
  String get acceptMeans => _t(
        'القبول يعني أن الملخص يطابق وصف المالك، وليس تشخيصاً.',
        "Accepting means the summary matches the owner's description. It isn't a diagnosis.",
      );
  String get acceptTitle => _t('قبول الملخص؟', 'Accept the summary?');
  String get disregardTitle => _t('تجاهل الملخص؟', 'Disregard the summary?');
  String get acceptMessage => _t(
        'سيُسجَّل أنك راجعت الملخص ووجدته مطابقاً لوصف المالك. يبقى الملخص استرشادياً وليس تشخيصاً، ولا يمكن تغيير القرار بعد ذلك.',
        "This records that you reviewed the summary and found it matches the owner's description. The summary stays "
            "advisory, not a diagnosis, and the decision can't be changed later.",
      );
  String get disregardMessage => _t(
        'لن يُعرض الملخص بعد ذلك، ويبقى وصف المالك الأصلي كما هو. لا يمكن تغيير القرار بعد ذلك.',
        "The summary won't be shown anymore, and the owner's original description stays as it is. The decision can't "
            'be changed later.',
      );
  String get acceptConfirm => _t('قبول الملخص', 'Accept summary');
  String get disregardConfirm => _t('تجاهل الملخص', 'Disregard summary');
  String get acceptedSnack => _t('تم قبول الملخص.', 'Summary accepted.');
  String get disregardedSnack => _t('تم تجاهل الملخص.', 'Summary disregarded.');
  String get editSaved => _t('تم حفظ تعديل الملخص.', 'Summary changes saved.');

  // Summary editor.
  String get editorNotice => _t(
        'صحّح ما يلزم فقط. يبقى وصف المالك الأصلي كما هو، ويبقى الملخص معلَّماً بأنه من الذكاء الاصطناعي وأنك عدّلته.',
        "Correct only what's needed. The owner's original description stays as it is, and the summary stays marked "
            'as written by the AI and edited by you.',
      );
  String get fields => _t('الحقول', 'Fields');
  String get noSymptoms => _t('لا توجد أعراض في الملخص.', 'The summary has no symptoms.');
  String symptomNumber(int n) => _t('عرض $n', 'Symptom $n');
  String get addSymptom => _t('إضافة عرض', 'Add symptom');
  String get removeSymptom => _t('حذف العرض', 'Remove symptom');
  String get saveEdit => _t('حفظ التعديل', 'Save changes');
  String get keepOneItem => _t('أبقِ عنصراً واحداً على الأقل في الملخص.', 'Keep at least one item in the summary.');
  String get addedByVet => _t('أضافه الطبيب، دون اقتباس من المالك', 'Added by the vet, not quoted from the owner');
  String fromOwner(String quote) => _t('من كلام المالك: «$quote»', "Owner's words: “$quote”");

  // Server error codes of vet_case_summary, review_summary and edit_summary.
  String get alreadyReviewed => _t('تمت مراجعة هذا الملخص من قبل.', 'This summary has already been reviewed.');
  String get noSummaryToReview => _t('لا يوجد ملخص بانتظار المراجعة.', 'There is no summary waiting for review.');
  String get notAssigned => _t('هذه الحالة غير مسندة إليك.', "This case isn't assigned to you.");
  String get badAction => _t('تعذّر تنفيذ هذا الإجراء.', "This action couldn't be completed.");
  String get noSummaryToEdit => _t('لا يوجد ملخص يمكن تعديله.', 'There is no summary to edit.');
  String get badSummary => _t(
        'أبقِ عنصراً واحداً على الأقل في الملخص، ولا يزيد أي عنصر على ٣٠٠ حرف.',
        'Keep at least one item in the summary, and no item longer than 300 characters.',
      );
  String get quoteNotFromOwner =>
      _t('لا يمكن نسب كلام إلى المالك لم يكتبه.', "Words the owner didn't write can't be attributed to them.");
}
