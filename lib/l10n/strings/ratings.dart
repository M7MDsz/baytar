part of '../l10n.dart';

/// Rating a consultation, and the ratings on a vet's profile (US-38).
class RatingsStrings extends _Strings {
  const RatingsStrings(super.isEnglish);

  // Error codes of rate_consultation.
  Map<String, String> get errors => {
        'already_rated': _t('قيّمت هذه الاستشارة من قبل.', "You've already rated this consultation."),
        'rating_closed': _t(
          'انتهت مدة التقييم (١٤ يوماً بعد الاستشارة).',
          'The rating period has ended (14 days after the consultation).',
        ),
        'outcome_not_documented': _t(
          'يمكنك التقييم بعد أن يوثّق الطبيب نتيجة الاستشارة.',
          'You can rate it once the vet has documented the consultation outcome.',
        ),
        'appointment_cancelled': _t('لا يمكن تقييم موعد ملغى.', "A canceled appointment can't be rated."),
        'not_your_consultation': _t('هذه الاستشارة ليست في حسابك.', "This consultation isn't in your account."),
        'bad_stars': _t('اختر من نجمة إلى خمس نجوم.', 'Choose from 1 to 5 stars.'),
        'comment_too_long': _t('التعليق طويل، الحد ٣٠٠ حرف.', 'The comment is too long. The limit is 300 characters.'),
      };

  /// The number of ratings: «تقييم واحد»، «تقييمان»، «٣ تقييمات»، «١٢ تقييماً». [digits] is [n] in Arabic-Indic digits.
  String ratingCount(int n, String digits) {
    if (n == 1) return _t('تقييم واحد', '1 rating');
    if (n == 2) return _t('تقييمان', '2 ratings');
    final mod100 = n % 100;
    if (mod100 >= 3 && mod100 <= 10) return _t('$digits تقييمات', '$n ratings');
    return _t('$digits تقييماً', '$n ratings');
  }

  // Stars. [digits] is the number in the language's digits.
  String starTooltip(int n, String digits) => _t('$digits من ٥', n == 1 ? '1 star' : '$n stars');
  String starsOutOfFive(String digits) => _t('$digits من ٥ نجوم', '$digits of 5 stars');

  // The rating section.
  String get chooseStarsFirst => _t('اختر عدد النجوم أولاً.', 'Choose a star rating first.');
  String get thanks => _t('شكراً، وصل تقييمك.', 'Thanks, we got your rating.');
  String get yourRating => _t('تقييمك', 'Your rating');

  /// [day] is the formatted date.
  String ratedOn(String day) => _t('قيّمتها يوم $day', 'You rated it on $day');
  String get closed => _t(
        'انتهت مدة تقييم هذه الاستشارة (١٤ يوماً بعدها).',
        'Rating for this consultation has closed (14 days after it).',
      );
  String get howWasIt => _t('كيف كانت الاستشارة؟', 'How was the consultation?');
  String get helpsOthers =>
      _t('يساعد تقييمك المالكين الآخرين على اختيار طبيبهم.', 'Your rating helps other owners choose their vet.');
  String get commentLabel => _t('تعليق (اختياري)', 'Comment (optional)');
  String get commentHint =>
      _t('يظهر في ملف الطبيب باسمك الأول فقط', "Shown on the vet's profile with your first name only");
  String get send => _t('إرسال التقييم', 'Send rating');

  /// [day] is the formatted date.
  String availableUntil(String day) => _t('متاح حتى $day، مرة واحدة.', 'You can rate it once, until $day.');
}
