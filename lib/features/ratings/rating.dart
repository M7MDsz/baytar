import '../../core/formatting.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';

/// US-38: where rating one consultation stands for its owner (`my_consultation_rating`).
enum RatingState {
  /// The owner can rate it until [ConsultationRating.closesAt].
  available,

  /// The owner already rated it (once only).
  rated,

  /// The 14 days after the consultation have passed.
  closed,

  /// Cancelled, or the outcome is not documented yet.
  unavailable;

  static RatingState parse(Object? raw) => values.firstWhere((s) => s.name == raw, orElse: () => unavailable);
}

/// The longest comment the server accepts.
const maxRatingComment = 300;

class ConsultationRating {
  const ConsultationRating({required this.state, this.stars, this.comment, this.ratedAt, this.closesAt});

  final RatingState state;
  final int? stars;
  final String? comment;
  final DateTime? ratedAt;
  final DateTime? closesAt;

  factory ConsultationRating.fromMap(Map<String, dynamic> m) => ConsultationRating(
        state: RatingState.parse(m['state']),
        stars: (m['stars'] as num?)?.toInt(),
        comment: m['comment'] as String?,
        ratedAt: parseTsOrNull(m['rated_at']),
        closesAt: parseTsOrNull(m['closes_at']),
      );
}

/// One comment on a veterinarian's profile, with only the owner's first name.
class VetReview {
  const VetReview({required this.stars, required this.comment, required this.ownerFirstName, required this.ratedAt});

  final int stars;
  final String comment;
  final String ownerFirstName;
  final DateTime ratedAt;

  factory VetReview.fromMap(Map<String, dynamic> m) => VetReview(
        stars: (m['stars'] as num).toInt(),
        comment: m['comment'] as String? ?? '',
        ownerFirstName: m['owner_first_name'] as String? ?? '',
        ratedAt: parseTs(m['rated_at']),
      );
}

/// The codes `rate_consultation` raises, in the app's words.
Map<String, String> get ratingErrors => l10n.ratings.errors;

/// «تقييم واحد»، «تقييمان»، «٣ تقييمات»، «١٢ تقييماً».
String ratingCountLabel(int n) => l10n.ratings.ratingCount(n, arabicDigits(n));
