import 'package:tarag/features/track_records/domain/entities/track_record.dart';
import 'package:tarag/l10n/app_localizations.dart';

String trackRecordStatusLabel(AppLocalizations l10n, TrackRecord record) {
  if (record.isPending) return l10n.pendingUpload;
  return switch (record.verificationStatus) {
    'verified' =>
      record.awardedPoints > 0
          ? '${l10n.verified} · ${record.awardedPoints} pts'
          : l10n.verified,
    'needs_review' => record.reviewReason != null
        ? '${l10n.needsReview}: ${record.reviewReason}'
        : l10n.needsReview,
    'rejected' => record.rejectionCode != null
        ? '${l10n.rejected}: ${record.rejectionCode}'
        : l10n.rejected,
    'not_required' => l10n.savedManual,
    _ => record.method == 'manual' ? l10n.savedManual : l10n.verified,
  };
}
