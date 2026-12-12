part of '../l10n.dart';

/// The administrator's dashboard (US-39): the period, the figures, the AI summary shares and the CSV.
class DashboardStrings extends _Strings {
  const DashboardStrings(super.isEnglish);

  // Errors from the database.
  String get errorForbidden => _t('لوحة المتابعة للمشرفين فقط.', 'The dashboard is for admins only.');
  String get errorBadPeriod => _t('اختر فترة تنتهي بعد بدايتها.', 'Choose a period that ends after it starts.');

  // Period.
  String get title => _t('لوحة المتابعة', 'Dashboard');
  String get last7Days => _t('آخر ٧ أيام', 'Last 7 days');
  String get last30Days => _t('آخر ٣٠ يوماً', 'Last 30 days');
  String get customRange => _t('فترة محددة', 'Custom range');
  String get chooseRange => _t('اختر الفترة', 'Choose the period');
  String get show => _t('عرض', 'Show');

  // Figures.
  String get service => _t('الخدمة', 'Service');
  String get newOwnerAccounts => _t('حسابات مالكين جديدة', 'New owner accounts');
  String get verifiedVets => _t('أطباء تم التحقق منهم', 'Verified vets');
  String get submittedCases => _t('حالات مرسلة', 'Submitted cases');
  String get completedConsultations => _t('استشارات مكتملة', 'Completed consultations');
  String get canceledAppointments => _t('مواعيد ملغاة', 'Canceled appointments');
  String get averageRating => _t('متوسط تقييم الاستشارات', 'Average consultation rating');
  String get ratingCount => _t('عدد التقييمات', 'Number of ratings');
  String get pendingVerifications => _t('طلبات تحقق معلّقة الآن', 'Verification requests pending now');

  // AI summaries.
  String get aiSummaries => _t('ملخصات الذكاء الاصطناعي', 'AI summaries');
  String get noSummaries => _t('لا توجد ملخصات في هذه الفترة.', 'No summaries in this period.');

  /// [digits] is [n] written with the digits of the language in use.
  String summariesOutOf(int n, String digits) => _t(
        'من $digits ملخصاً لحالات هذه الفترة',
        n == 1 ? 'Out of 1 summary for cases in this period' : 'Out of $digits summaries for cases in this period',
      );
  String get summaryAccepted => _t('قُبلت كما هي', 'Accepted as is');
  String get summaryEdited => _t('عدّلها الطبيب', 'Edited by the vet');
  String get summaryDisregarded => _t('تم تجاهلها', 'Disregarded');
  String get summaryNotGenerated => _t('تعذّر إنشاؤها', "Couldn't be generated");
  String get summaryAwaiting => _t('بانتظار المراجعة', 'Awaiting review');

  /// A summary group's count and share, both already written with the digits of the language in use.
  String countAndPercent(String count, String percent) => _t('$count · $percent٪', '$count · $percent%');

  // CSV.
  String get download => _t('تنزيل الأرقام (CSV)', 'Download figures (CSV)');
  String get totalsOnly => _t(
        'أرقام إجمالية فقط، دون أسماء أو بيانات تواصل أو أوصاف حالات.',
        'Totals only, with no names, contact details or case descriptions.',
      );
  String get csvSaved => _t('تم حفظ ملف CSV بالأرقام نفسها.', 'CSV file saved with the same figures.');
  String get csvMetric => _t('المؤشر', 'Metric');
  String get csvCount => _t('العدد', 'Count');
  String get csvShare => _t('النسبة', 'Share');
  String get csvPeriod => _t('الفترة', 'Period');
  String csvSummaryGroup(String group) => _t('ملخصات $group', 'AI summaries: $group');
}
