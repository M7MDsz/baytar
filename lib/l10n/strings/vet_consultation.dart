part of '../l10n.dart';

/// The vet's side of the consultation room: ending it and the case panel (US-19).
class VetConsultationStrings extends _Strings {
  const VetConsultationStrings(super.isEnglish);

  // Ending the consultation.
  String get endButton => _t('إنهاء', 'End');
  String get leaveTitle => _t('مغادرة الاستشارة', 'Leave the consultation');
  String get leaveBody => _t(
        'هل انتهت الاستشارة؟ عند الإنهاء يُسجّل وقت الانتهاء وتنتقل لتوثيق النتيجة.',
        'Is the consultation over? Ending it records the end time and takes you to document the outcome.',
      );
  String get leaveForNow => _t('مغادرة مؤقتة', 'Leave for now');
  String get endConsultation => _t('إنهاء الاستشارة', 'End consultation');
  String get notInProgress => _t('هذه الاستشارة غير جارية.', "This consultation isn't in progress.");

  // The case panel.
  String get cannotViewCase => _t('لا يمكنك عرض هذه الحالة.', "You can't view this case.");
  String get caseNumber => _t('رقم الحالة', 'Case number');
  String get breed => _t('السلالة', 'Breed');
  String get sex => _t('الجنس', 'Sex');
  String get age => _t('العمر', 'Age');
  String get weight => _t('الوزن', 'Weight');
  String get knownConditions => _t('حالات معروفة', 'Known conditions');
  String get allergies => _t('الحساسية', 'Allergies');

  /// [years] is the age as stored.
  String ageYears(Object years) => _t('$years سنة', years == 1 ? '1 year' : '$years years');

  /// [kg] is the weight as stored.
  String weightKg(Object kg) => _t('$kg كجم', '$kg kg');
  String get ownerDescription => _t('وصف المالك', "Owner's description");
  String get noDescription => _t('لا يوجد وصف مكتوب.', 'No written description.');
  String get hasVoiceDescription => _t(
        'أرفق المالك وصفاً صوتياً (متاح في صفحة الحالة).',
        'The owner attached a voice description (available on the case page).',
      );
}
