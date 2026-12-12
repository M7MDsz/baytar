part of '../l10n.dart';

/// The consultation room (video, voice, text chat) for the owner and the vet (US-14, US-15, US-19).
class ConsultationStrings extends _Strings {
  const ConsultationStrings(super.isEnglish);

  // Communication modes (US-15).
  String get modeVideo => _t('فيديو', 'Video');
  String get modeVoice => _t('صوت فقط', 'Voice only');
  String get modeText => _t('رسائل نصية', 'Text chat');
  String get modeVideoHint => _t('صورة وصوت', 'Picture and sound');
  String get modeVoiceHint => _t('تُطفأ الكاميرا ويستمر الصوت', 'The camera turns off and the audio continues');
  String get modeTextHint =>
      _t('يُطفأ الصوت والكاميرا وتكملان بالكتابة', 'Audio and camera turn off and you both continue in writing');

  // What the vet sees about the owner's mode.
  String get ownerOnVideo => _t('المالك يتواصل بالفيديو', 'The owner is on video');
  String get ownerOnVoice => _t('المالك يتواصل بالصوت فقط', 'The owner is on voice only');
  String get ownerOnText => _t('المالك يتواصل بالرسائل النصية', 'The owner is on text chat');

  /// The chat line when the owner changes mode; [mode] is the mode's label.
  String modeChangeLine(String mode) => _t('تحوّل المالك إلى: $mode', 'The owner switched to ${mode.toLowerCase()}');

  // A mode this device cannot use.
  String get videoUnavailable => _t(
        'الفيديو غير متاح: لا توجد كاميرا على هذا الجهاز أو لم يُسمح لبيطار باستخدامها. جرّب الصوت فقط أو الرسائل النصية.',
        "Video isn't available: this device has no camera, or Baytar isn't allowed to use it. Try voice only or text chat.",
      );
  String get voiceUnavailable => _t(
        'الصوت غير متاح: لا يوجد ميكروفون أو لم يُسمح لبيطار باستخدامه. يمكنك المتابعة بالرسائل النصية.',
        "Voice isn't available: there's no microphone, or Baytar isn't allowed to use it. You can continue with text chat.",
      );

  // Error codes of set_consultation_mode and send_consultation_message.
  Map<String, String> get chatErrors => {
        'not_in_consultation': _t('الاستشارة غير جارية الآن.', "The consultation isn't in progress right now."),
        'empty_message': _t('اكتب رسالتك أولاً.', 'Write your message first.'),
        'message_too_long': _t(
          'الرسالة طويلة، الحد ١٠٠٠ حرف.',
          'The message is too long. The limit is 1,000 characters.',
        ),
        'owner_only': _t('تغيير طريقة التواصل للمالك فقط.', 'Only the owner can change the communication mode.'),
        'bad_mode': _t('طريقة التواصل غير معروفة.', 'Unknown communication mode.'),
      };

  // Why joining was refused (join_consultation and consultation-token).
  Map<String, String> get joinRefused => {
        'too_early': _t(
          'لم يحن وقت الاستشارة بعد. يمكنك الدخول قبل الموعد بدقائق.',
          "It's not time for the consultation yet. You can join a few minutes before it starts.",
        ),
        'too_late': _t('انتهى وقت الدخول إلى هذه الاستشارة.', 'The time to join this consultation has passed.'),
        'cancelled': _t('هذا الموعد ملغى.', 'This appointment was canceled.'),
        'forbidden': _t('لا يمكنك الدخول إلى هذه الاستشارة.', "You can't join this consultation."),
        'not_found': _t('لم يتم العثور على الموعد.', "We couldn't find this appointment."),
      };
  String get joinFailed => _t('تعذر الدخول إلى الاستشارة.', "Couldn't join the consultation.");

  // The room.
  String get title => _t('الاستشارة', 'Consultation');
  String get connecting => _t('جارٍ الاتصال...', 'Connecting...');
  String get devicesFailed => _t(
        'تعذّر تشغيل الكاميرا أو الميكروفون. اسمح لبيطار باستخدامهما ثم أعد المحاولة من الأزرار.',
        "Couldn't turn on the camera or microphone. Allow Baytar to use them, then try again with the buttons.",
      );
  String get modeChangeFailed =>
      _t('تعذّر تغيير طريقة التواصل الآن.', "Couldn't change the communication mode right now.");

  /// After the owner changes mode; [mode] is the mode's label.
  String continuingIn(String mode) => _t('تكمل الاستشارة الآن: $mode', 'Now continuing with ${mode.toLowerCase()}');

  /// The owner's mode chip; [mode] is the mode's label.
  String yourMode(String mode) => _t('طريقتك: $mode', 'Your mode: $mode');
  String get mute => _t('كتم الصوت', 'Mute');
  String get unmute => _t('تشغيل الصوت', 'Unmute');
  String get cameraOff => _t('إيقاف الكاميرا', 'Turn camera off');
  String get cameraOn => _t('تشغيل الكاميرا', 'Turn camera on');
  String get changeMode => _t('تغيير طريقة التواصل', 'Change communication mode');
  String get hideMessages => _t('إخفاء الرسائل', 'Hide messages');
  String get messages => _t('الرسائل', 'Messages');
  String get caseDetails => _t('تفاصيل الحالة', 'Case details');
  String get leave => _t('مغادرة', 'Leave');
  String get owner => _t('المالك', 'Owner');
  String get vet => _t('الطبيب', 'Vet');

  // The dark stage when there is no video.
  String get waitingForOther => _t('بانتظار انضمام الطرف الآخر...', 'Waiting for the other person to join...');
  String get voiceCallWithVet => _t('مكالمة صوتية مع الطبيب', 'Voice call with the vet');
  String get textWithVet => _t('متصل بالطبيب · تكملان بالرسائل', 'Connected to the vet · chatting by text');
  String get vetCameraOff => _t('الطبيب متصل، والكاميرا لديه مطفأة', 'The vet is connected, with their camera off');
  String get ownerCameraOff => _t('المالك متصل، والكاميرا لديه مطفأة', 'The owner is connected, with their camera off');

  // The owner, when the vet leaves or ends the consultation.
  String get vetLeft => _t('غادر الطبيب الاتصال. يمكنك الانتظار هنا حتى يعود.', 'The vet left the call. You can wait here until they come back.');
  String get vetEndedTitle => _t('أنهى الطبيب الاستشارة', 'The vet ended the consultation');
  String get vetEndedBody => _t(
        'ستجد نتيجة الاستشارة وتعليمات العلاج في صفحة النتيجة بعد أن يعتمدها الطبيب.',
        "You'll find the outcome and care instructions on the outcome page once the vet approves them.",
      );
  String get viewOutcome => _t('عرض نتيجة الاستشارة', 'View consultation outcome');

  // The text chat.
  String get stillConnected => _t('الاستشارة ما زالت متصلة', 'The consultation is still connected');

  /// [other] is the other side's label («الطبيب» / «المالك»).
  String noMessagesYet(String other) => _t(
        'لا توجد رسائل بعد. اكتب رسالتك وسيقرؤها $other فوراً.',
        'No messages yet. Write a message and the ${other.toLowerCase()} will see it right away.',
      );
  String get messageHint => _t('اكتب رسالة…', 'Write a message…');
  String get send => _t('إرسال', 'Send');

  // The mode sheet.
  String get modeSheetTitle => _t('طريقة التواصل', 'Communication mode');
  String get modeSheetHint => _t(
        'غيّرها إذا ضعف الاتصال. تبقى الاستشارة متصلة ويرى الطبيب اختيارك.',
        'Change it if the connection gets weak. The consultation stays connected and the vet sees your choice.',
      );
}
