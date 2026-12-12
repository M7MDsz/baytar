part of '../l10n.dart';

/// The owner's sent case: its details, the vet's information requests and the owner's reply.
class CaseReviewStrings extends _Strings {
  const CaseReviewStrings(super.isEnglish);

  // Sent case page.
  String get caseDetails => _t('تفاصيل الحالة', 'Case details');
  String get caseNumber => _t('رقم الحالة', 'Case number');
  String get animal => _t('الحيوان', 'Animal');
  String get sentAt => _t('أُرسلت', 'Sent');
  String get reply => _t('الرد', 'Reply');
  String get description => _t('الوصف', 'Description');
  String get noWrittenDescription => _t('لا يوجد وصف مكتوب.', 'No written description.');
  String get attachments => _t('المرفقات', 'Attachments');
  String get noAttachments => _t('لا توجد مرفقات.', 'No attachments.');

  // Information requests.
  String get infoRequest => _t('طلب معلومات', 'Information request');
  String infoRequestAt(String when) => _t('طلب معلومات · $when', 'Information request · $when');
  String get awaitingReply => _t('بانتظار الرد', 'Awaiting reply');
  String get answered => _t('تم الرد', 'Answered');
  String get ownerReply => _t('رد المالك:', "Owner's reply:");

  // Answering a request.
  String get replyField => _t('ردك على الطبيب', 'Your reply to the vet');
  String get sendReply => _t('إرسال الرد', 'Send reply');
  String get writeReplyFirst => _t('اكتب ردك أولاً', 'Write your reply first');
  String get replySent => _t('تم إرسال ردك إلى الطبيب', 'Your reply was sent to the vet');
  String get alreadyAnswered => _t('تم الرد على هذا الطلب مسبقاً.', 'This request has already been answered.');
}
