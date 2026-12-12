part of '../l10n.dart';

/// The consultation record as a PDF (US-44): the download section and the page that verifies a record's code.
/// The PDF document itself stays in Arabic.
class RecordsStrings extends _Strings {
  const RecordsStrings(super.isEnglish);

  // Errors from the database.
  String get errorNotFound =>
      _t('لم نجد هذه الاستشارة في سجلك.', "We couldn't find this consultation in your records.");
  String get errorNotReady => _t(
        'يصبح السجل متاحاً بعد أن يعتمد الطبيب نتيجة الاستشارة.',
        'The record becomes available once the vet approves the consultation outcome.',
      );

  // Download section.
  String get sectionTitle => _t('سجل الاستشارة PDF', 'Consultation record (PDF)');
  String get sectionText => _t(
        'نسخة رسمية من هذه الاستشارة لعرضها على عيادة بيطرية: بيانات الحيوان، التشخيص، الوصفة، الإحالة، واعتماد الطبيب '
            'برقم ترخيصه، مع رمز تتحقق به العيادة من صحة السجل.',
        "An official copy of this consultation to show a veterinary clinic: the animal's details, the diagnosis, the "
            "prescription, the referral and the vet's approval with their license number, plus a code the clinic can "
            'use to verify the record.',
      );
  String get download => _t('تنزيل السجل PDF', 'Download record (PDF)');
  String ready(String fileName) => _t('جُهّز السجل: $fileName', 'Record ready: $fileName');
  String get codeLabel => _t('رمز التحقق: ', 'Verification code: ');
  String code(String code) => _t('رمز التحقق: $code', 'Verification code: $code');

  // Verify page.
  String get verifyTitle => _t('التحقق من سجل', 'Verify a record');
  String get verifyIntro => _t(
        'أدخل رمز التحقق المطبوع أسفل سجل الاستشارة.',
        'Enter the verification code printed at the bottom of the consultation record.',
      );
  String get codeField => _t('رمز التحقق', 'Verification code');
  String get badCode => _t(
        'أدخل الرمز كما في السجل، مثل BTR-7KQ4-M9XD.',
        'Enter the code as it appears on the record, for example BTR-7KQ4-M9XD.',
      );
  String get verify => _t('تحقّق', 'Verify');
  String get noRecord => _t(
        'لا يوجد سجل بهذا الرمز في بيطار. تأكد من الرمز، أو اطلب من المالك سجلاً جديداً.',
        'No Baytar record has this code. Check the code, or ask the owner for a new record.',
      );
  String get verified => _t('سجل موثّق صادر من بيطار', 'Verified record issued by Baytar');
  String get caseNumber => _t('رقم الحالة', 'Case number');
  String get consultationDate => _t('تاريخ الاستشارة', 'Consultation date');
  String get species => _t('نوع الحيوان', 'Species');
  String get vet => _t('الطبيب', 'Vet');
  String get licenseNumber => _t('رقم الترخيص', 'License number');
  String get approvedBy => _t('اعتمده الطبيب', 'Approved by the vet');
  String dateAndTime(String date, String time) => _t('$date، $time', '$date, $time');
  String get matchCheck =>
      _t('تأكد أن هذه البيانات تطابق السجل الذي بين يديك.', 'Make sure these details match the record you have.');
}
