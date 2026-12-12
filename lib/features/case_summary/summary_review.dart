import '../../core/formatting.dart';
import '../../l10n/l10n.dart';
import '../voice/model/transcript_label.dart';
import 'model/case_summary.dart';

/// US-27 accept, US-28 disregard. The names are the `p_action` values of `review_summary`.
enum ReviewAction { accept, disregard }

/// The codes `vet_case_summary` and `review_summary` raise, in the app's words.
Map<String, String> get summaryReviewErrors => {
      'already_reviewed': l10n.summary.alreadyReviewed,
      'no_summary_to_review': l10n.summary.noSummaryToReview,
      'not_assigned': l10n.summary.notAssigned,
      'bad_action': l10n.summary.badAction,
      'no_summary_to_edit': l10n.summary.noSummaryToEdit,
      'bad_summary': l10n.summary.badSummary,
      'quote_not_from_owner': l10n.summary.quoteNotFromOwner,
    };

/// US-25: what `vet_case_summary` returns for one case: the owner's original description, the recording and its
/// transcript, next to the AI summary and the veterinarian's decision on it.
class VetCaseSummary {
  const VetCaseSummary({
    required this.transcriptLabel,
    required this.status,
    this.description,
    this.voicePath,
    this.transcript,
    this.content,
    this.reviewerName,
    this.reviewedAt,
    this.aiContent,
    this.editorName,
    this.editedAt,
  });

  /// The owner's original text, exactly as sent. Never replaced by the summary.
  final String? description;
  final String? voicePath;
  final String? transcript;
  final TranscriptLabel transcriptLabel;
  final SummaryStatus status;

  /// Only while generated or accepted: a disregarded summary has no content, so it can never be shown as accepted.
  final SummaryContent? content;
  final String? reviewerName;
  final DateTime? reviewedAt;

  /// US-26: what the AI wrote, when the veterinarian edited it ([content] is then their latest version), and who
  /// edited it when. Null for a summary that was never edited.
  final SummaryContent? aiContent;
  final String? editorName;
  final DateTime? editedAt;

  bool get edited => editedAt != null;

  factory VetCaseSummary.fromRow(Map<String, dynamic> m) {
    final status = SummaryStatus.parse(m['summary_status']);
    final label = TranscriptLabel.parse(m['transcript_label']);
    return VetCaseSummary(
      description: m['description'] as String?,
      voicePath: m['voice_path'] as String?,
      transcript: label.hasText ? m['transcript'] as String? : null,
      transcriptLabel: label,
      status: status,
      content: status.hasContent ? SummaryContent.fromJson(m['summary_content']) : null,
      reviewerName: m['reviewed_by_name'] as String?,
      reviewedAt: parseTsOrNull(m['reviewed_at']),
      aiContent: status.hasContent ? SummaryContent.fromJson(m['ai_content']) : null,
      editorName: m['edited_by_name'] as String?,
      editedAt: parseTsOrNull(m['edited_at']),
    );
  }
}

/// «د. سارة» from a full name (in English «Dr. Bennett», by surname); an existing «د.» or «Dr.» is not repeated.
String doctorTitle(String? fullName) {
  const titles = {'د.', 'د', 'Dr.', 'Dr'};
  final words = (fullName ?? '').trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty && !titles.contains(w));
  if (words.isEmpty) return l10n.summary.theVet;
  return l10n.summary.doctor(l10n.isEnglish ? words.last : words.first);
}

/// After a decision: who made it and when, for example «قبله د. سارة · 2 نوفمبر 9:40 م». Null before one.
String? reviewCaption(SummaryStatus status, String? reviewerName, DateTime? reviewedAt) {
  if (!status.reviewed) return null;
  final who = doctorTitle(reviewerName);
  return [
    status == SummaryStatus.accepted ? l10n.summary.acceptedBy(who) : l10n.summary.disregardedBy(who),
    if (reviewedAt != null) _decisionTime(reviewedAt),
  ].join(' · ');
}

/// US-26: after an edit, who edited it and when, and that it still comes from the AI, for example
/// «عدّله د. سارة · 12 نوفمبر 9:40 م · الأصل من الذكاء الاصطناعي». Null for a summary that was never edited.
String? editCaption(String? editorName, DateTime? editedAt) {
  if (editedAt == null) return null;
  return [
    l10n.summary.editedBy(doctorTitle(editorName)),
    _decisionTime(editedAt),
    l10n.summary.originallyFromAi,
  ].join(' · ');
}

/// «2 نوفمبر 9:40 م» / "November 2, 9:40 PM".
String _decisionTime(DateTime at) => dateFormat('d MMMM h:mm a', 'MMMM d, h:mm a').format(at.toLocal());
