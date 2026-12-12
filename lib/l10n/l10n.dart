/// The app's two languages. Arabic is the default and the app is right-to-left in it; English is optional and
/// left-to-right. Every text the app shows lives in the string groups below, Arabic and English side by side.
///
/// Use the [l10n] getter anywhere, with or without a BuildContext: `Text(l10n.common.retry)`.
/// When the language changes, [AppLanguageScope] rebuilds the whole widget tree, so every screen picks up the new
/// texts at once without losing its state.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'strings/admin.dart';
part 'strings/animals.dart';
part 'strings/auth.dart';
part 'strings/booking.dart';
part 'strings/case_review.dart';
part 'strings/cases.dart';
part 'strings/common.dart';
part 'strings/consultation.dart';
part 'strings/dashboard.dart';
part 'strings/follow_ups.dart';
part 'strings/history.dart';
part 'strings/no_show.dart';
part 'strings/notifications.dart';
part 'strings/outcomes.dart';
part 'strings/ratings.dart';
part 'strings/records.dart';
part 'strings/reminders.dart';
part 'strings/reschedule.dart';
part 'strings/slots.dart';
part 'strings/summary.dart';
part 'strings/treatment_notes.dart';
part 'strings/vet_appointments.dart';
part 'strings/vet_cases.dart';
part 'strings/vet_consultation.dart';
part 'strings/vet_registration.dart';
part 'strings/vets.dart';
part 'strings/voice.dart';

/// The texts for the language in use.
AppStrings get l10n => AppLanguage.instance.isEnglish ? AppStrings.en : AppStrings.ar;

/// The language in use. Kept on the device; on the web, `?lang=en` or `?lang=ar` in the address picks it too.
class AppLanguage extends ValueNotifier<Locale> {
  AppLanguage._() : super(arabic);

  static final instance = AppLanguage._();

  static const arabic = Locale('ar');
  static const english = Locale('en');
  static const supported = [arabic, english];
  static const _key = 'baytar.language';

  bool get isEnglish => value.languageCode == 'en';

  /// Reads the saved choice before the first frame, so the app never flashes the other language.
  /// A `lang` parameter in the web address wins over the saved choice and is saved in its place.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final fromAddress = kIsWeb ? languageFromAddress(Uri.base) : null;
      final code = fromAddress ?? prefs.getString(_key);
      value = code == 'en' ? english : arabic;
      if (fromAddress != null) await prefs.setString(_key, fromAddress);
    } catch (e) {
      debugPrint('language not loaded: $e'); // first run without storage: stay in Arabic
    }
  }

  /// Switches the language and saves the choice.
  Future<void> choose(Locale locale) async {
    if (locale == value) return;
    value = locale.languageCode == 'en' ? english : arabic;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, value.languageCode);
    } catch (e) {
      debugPrint('language not saved: $e');
    }
  }

  /// `en` or `ar` from `?lang=` in the address, before or inside the `#/route` part; null when absent or unknown.
  @visibleForTesting
  static String? languageFromAddress(Uri address) {
    var code = address.queryParameters['lang'];
    final fragment = address.fragment;
    final q = fragment.indexOf('?');
    if (code == null && q >= 0) code = Uri.splitQueryString(fragment.substring(q + 1))['lang'];
    code = code?.toLowerCase();
    return code == 'en' || code == 'ar' ? code : null;
  }
}

/// Builds the app for the language in use and rebuilds every widget when it changes, so texts read through [l10n]
/// (also in const widgets) update at once and nothing loses its state.
class AppLanguageScope extends StatefulWidget {
  const AppLanguageScope({super.key, required this.builder});

  final Widget Function(BuildContext context, Locale locale) builder;

  @override
  State<AppLanguageScope> createState() => _AppLanguageScopeState();
}

class _AppLanguageScopeState extends State<AppLanguageScope> {
  @override
  void initState() {
    super.initState();
    AppLanguage.instance.addListener(_changed);
  }

  @override
  void dispose() {
    AppLanguage.instance.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    void rebuild(Element e) {
      e.markNeedsBuild();
      e.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, AppLanguage.instance.value);
}

/// All texts, one group per feature.
class AppStrings {
  const AppStrings._(this.isEnglish);

  static const ar = AppStrings._(false);
  static const en = AppStrings._(true);

  final bool isEnglish;

  /// The locale for intl dates and numbers.
  String get localeName => isEnglish ? 'en' : 'ar';

  AdminStrings get admin => AdminStrings(isEnglish);
  AnimalsStrings get animals => AnimalsStrings(isEnglish);
  AuthStrings get auth => AuthStrings(isEnglish);
  BookingStrings get booking => BookingStrings(isEnglish);
  CaseReviewStrings get caseReview => CaseReviewStrings(isEnglish);
  CasesStrings get cases => CasesStrings(isEnglish);
  CommonStrings get common => CommonStrings(isEnglish);
  ConsultationStrings get consultation => ConsultationStrings(isEnglish);
  DashboardStrings get dashboard => DashboardStrings(isEnglish);
  FollowUpsStrings get followUps => FollowUpsStrings(isEnglish);
  HistoryStrings get history => HistoryStrings(isEnglish);
  NoShowStrings get noShow => NoShowStrings(isEnglish);
  NotificationsStrings get notifications => NotificationsStrings(isEnglish);
  OutcomesStrings get outcomes => OutcomesStrings(isEnglish);
  RatingsStrings get ratings => RatingsStrings(isEnglish);
  RecordsStrings get records => RecordsStrings(isEnglish);
  RemindersStrings get reminders => RemindersStrings(isEnglish);
  RescheduleStrings get reschedule => RescheduleStrings(isEnglish);
  SlotsStrings get slots => SlotsStrings(isEnglish);
  SummaryStrings get summary => SummaryStrings(isEnglish);
  TreatmentNotesStrings get treatmentNotes => TreatmentNotesStrings(isEnglish);
  VetAppointmentsStrings get vetAppointments => VetAppointmentsStrings(isEnglish);
  VetCasesStrings get vetCases => VetCasesStrings(isEnglish);
  VetConsultationStrings get vetConsultation => VetConsultationStrings(isEnglish);
  VetRegistrationStrings get vetRegistration => VetRegistrationStrings(isEnglish);
  VetsStrings get vets => VetsStrings(isEnglish);
  VoiceStrings get voice => VoiceStrings(isEnglish);
}

/// Base of every string group: [_t] returns the Arabic or the English text.
abstract class _Strings {
  const _Strings(this.isEnglish);

  final bool isEnglish;

  String _t(String ar, String en) => isEnglish ? en : ar;
}
