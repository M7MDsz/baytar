part of '../l10n.dart';

/// Marking a no-show when the other side never joined (US-43).
class NoShowStrings extends _Strings {
  const NoShowStrings(super.isEnglish);

  // The report button and its question.
  String get vetDidNotJoin => _t('الطبيب لم ينضم', "Vet didn't join");
  String get ownerDidNotJoin => _t('المالك لم ينضم', "Owner didn't join");
  String get vetDidNotJoinQuestion => _t('الطبيب لم ينضم؟', "Vet didn't join?");
  String get ownerDidNotJoinQuestion => _t('المالك لم ينضم؟', "Owner didn't join?");
  String get ownerReportMessage => _t(
        'ستُغلق الاستشارة كاستشارة فائتة ويصل للطبيب إشعار. يمكنك بعدها حجز موعد جديد للحالة نفسها.',
        'The consultation will be closed as missed and the vet will be notified. '
            'You can then book a new appointment for the same case.',
      );
  String get vetReportMessage => _t(
        'ستُغلق الاستشارة كاستشارة فائتة ويصل للمالك إشعار بأنه يستطيع حجز موعد جديد.',
        'The consultation will be closed as missed and the owner will be notified that they can book a new appointment.',
      );
  String get closeConsultation => _t('إغلاق الاستشارة', 'Close consultation');
  String get ownerReported =>
      _t('أُغلقت الاستشارة. يمكنك حجز موعد جديد.', 'Consultation closed. You can book a new appointment.');
  String get vetReported => _t('أُغلقت الاستشارة ووصل للمالك إشعار.', 'Consultation closed. The owner has been notified.');

  /// Before the 15 minutes: when the button will appear. [time] is already formatted.
  String ownerOpensAt(String time) => _t(
        'إذا لم ينضم الطبيب، يمكنك إغلاق الاستشارة كفائتة من $time.',
        "If the vet doesn't join, you can close the consultation as missed starting at $time.",
      );
  String vetOpensAt(String time) => _t(
        'إذا لم ينضم المالك، يمكنك إغلاق الاستشارة كفائتة من $time.',
        "If the owner doesn't join, you can close the consultation as missed starting at $time.",
      );

  // After a consultation was closed as missed.
  String get ownerVetMissed => _t(
        'لم ينضم الطبيب إلى الاستشارة في موعدها، فأُغلقت. نعتذر لك. حالتك ما زالت مفتوحة ويمكنك حجز موعد جديد الآن.',
        "The vet didn't join the consultation on time, so it was closed. We're sorry. "
            'Your case is still open and you can book a new appointment now.',
      );
  String get ownerYouMissed => _t(
        'لم تنضم إلى الاستشارة في موعدها، فأغلقها الطبيب. حالتك ما زالت مفتوحة ويمكنك حجز موعد جديد الآن.',
        "You didn't join the consultation on time, so the vet closed it. "
            'Your case is still open and you can book a new appointment now.',
      );
  String get newWithSameVet => _t('موعد جديد مع الطبيب نفسه', 'New appointment with the same vet');
  String get bookNew => _t('حجز موعد جديد', 'Book a new appointment');
  String get chooseAnotherVet => _t('اختيار طبيب آخر', 'Choose another vet');
  String get vetYouMissed => _t(
        'أبلغ المالك أنك لم تنضم إلى هذه الاستشارة في موعدها، فأُغلقت كفائتة.',
        "The owner reported that you didn't join this consultation on time, so it was closed as missed.",
      );
  String get vetOwnerMissed => _t(
        'أُغلقت هذه الاستشارة كفائتة لأن المالك لم ينضم. وصله إشعار ويمكنه حجز موعد جديد.',
        "This consultation was closed as missed because the owner didn't join. "
            'They were notified and can book a new appointment.',
      );

  // Server refusals (`report_no_show`).
  String get appointmentNotFound => _t('لم نجد هذه الاستشارة.', "We couldn't find this consultation.");
  String get notBooked => _t('هذه الاستشارة أُغلقت بالفعل.', 'This consultation has already been closed.');
  String get tooEarly => _t(
        'يمكنك الإبلاغ بعد مرور ١٥ دقيقة على بداية الموعد.',
        'You can report this 15 minutes after the appointment starts.',
      );
  String get joinFirst =>
      _t('انضم إلى الاستشارة أولاً، ثم انتظر ١٥ دقيقة.', 'Join the consultation first, then wait 15 minutes.');
  String get otherSideJoined => _t(
        'انضم الطرف الآخر إلى الاستشارة، فلا يمكن تسجيلها كغياب.',
        "The other side joined the consultation, so it can't be marked as a no-show.",
      );
}
