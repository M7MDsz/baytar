part of '../l10n.dart';

/// The voice description: the recorder, the player and the transcript of the recording.
/// The transcript itself is data and is shown as it is.
class VoiceStrings extends _Strings {
  const VoiceStrings(super.isEnglish);

  // Recorder.
  String get recordVoice => _t('تسجيل وصف صوتي', 'Record a voice description');

  /// While recording, with the time so far, e.g. «جارٍ التسجيل 0:42».
  String recordingFor(String elapsed) => _t('جارٍ التسجيل $elapsed', 'Recording $elapsed');
  String get stop => _t('إيقاف', 'Stop');
  String get micNotAllowed => _t(
        'الميكروفون غير متاح. اسمح لبيطار باستخدام الميكروفون من إعدادات الجهاز.',
        "The microphone isn't available. Allow Baytar to use the microphone in your device settings.",
      );
  String get micUnavailable =>
      _t('الميكروفون غير متاح على هذا الجهاز.', "The microphone isn't available on this device.");
  String get deleteRecording => _t('حذف التسجيل', 'Delete recording');
  String get deleteRecordingMessage => _t(
        'هل تريد حذف التسجيل الصوتي؟ يمكنك تسجيل بديل بعد الحذف.',
        'Delete the voice recording? You can record a new one afterwards.',
      );
  String get delete => _t('حذف', 'Delete');

  // Player.
  String get play => _t('تشغيل', 'Play');
  String get pause => _t('إيقاف مؤقت', 'Pause');

  // Transcript labels, shown in a pill next to the «نص التسجيل» / "Transcript" heading.
  String get labelAuto => _t('نص تلقائي', 'Auto-generated');
  String get labelOwner => _t('عدّله المالك', 'Edited by the owner');
  String get labelUnavailable => _t('النص غير متاح', 'Not available');

  // Transcript.
  String get transcribing => _t('جارٍ تحويل الصوت إلى نص…', 'Turning the recording into text…');
  String get transcribingHint => _t(
        'يجهز النص عادةً خلال 30 ثانية، ويمكنك متابعة تعبئة الحالة.',
        'The text is usually ready within 30 seconds. You can keep filling in the case.',
      );
  String get transcript => _t('نص التسجيل', 'Transcript');
  String get transcriptHelper => _t(
        'راجع النص وصحّح ما يلزم قبل الإرسال. التسجيل الأصلي يبقى مرفقاً للطبيب.',
        'Check the text and correct anything needed before sending. The original recording stays attached for the vet.',
      );
  String get saveCorrection => _t('حفظ التصحيح', 'Save correction');
  String get noSound => _t(
        'لم يُسمع أي صوت في التسجيل. تأكد أن الميكروفون يعمل وغير مكتوم، ثم احذف التسجيل وسجّل من جديد.',
        "No sound was heard in the recording. Make sure the microphone works and isn't muted, then delete the "
            'recording and record again.',
      );
  String get transcribeFailed => _t(
        'تعذّر تحويل التسجيل إلى نص هذه المرة. لا بأس، يمكنك إرسال الحالة وسيصل للطبيب التسجيل الصوتي فقط.',
        "The recording couldn't be turned into text this time. That's okay: you can still send the case, and the vet "
            'will get the voice recording only.',
      );
  String get transcribe => _t('تحويل التسجيل إلى نص', 'Turn the recording into text');
}
