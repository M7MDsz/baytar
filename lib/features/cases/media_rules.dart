/// US-05 attachment rules. Returns the reason, in the app's language, when the file is rejected, otherwise null.
library;

import '../../l10n/l10n.dart';

const maxMediaBytes = 30 * 1024 * 1024;
const maxVideoSeconds = 180;
const photoExtensions = {'jpg', 'jpeg', 'png'};
const videoExtensions = {'mp4'};

String? mediaRejection({required String extension, required int sizeBytes, int? durationSeconds}) {
  final ext = extension.toLowerCase();
  if (!photoExtensions.contains(ext) && !videoExtensions.contains(ext)) {
    return l10n.cases.unsupportedType;
  }
  if (sizeBytes > maxMediaBytes) return l10n.cases.fileTooLarge;
  if (videoExtensions.contains(ext) && durationSeconds != null && durationSeconds > maxVideoSeconds) {
    return l10n.cases.videoTooLong;
  }
  return null;
}

/// The size on an attachment chip: whole kilobytes under 1 MB (an 8.5 KB photo is «9 ك.ب», not «0.0 م.ب»),
/// otherwise megabytes with one decimal.
String mediaSizeLabel(int bytes) {
  const mb = 1024 * 1024;
  if (bytes < mb) {
    final kb = (bytes / 1024).round().clamp(1, 1023);
    return l10n.cases.kilobytes('$kb');
  }
  return l10n.cases.megabytes((bytes / mb).toStringAsFixed(1));
}

String mediaKind(String extension) => videoExtensions.contains(extension.toLowerCase()) ? 'video' : 'photo';

String mediaContentType(String extension) => switch (extension.toLowerCase()) {
      'png' => 'image/png',
      'mp4' => 'video/mp4',
      _ => 'image/jpeg',
    };
