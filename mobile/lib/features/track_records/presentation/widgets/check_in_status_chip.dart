import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/features/track_records/domain/entities/track_record.dart';
import 'package:tarag/l10n/app_localizations.dart';

class CheckInStatusChip extends StatelessWidget {
  const CheckInStatusChip({super.key, required this.record});

  final TrackRecord record;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final (Color color, IconData icon, String label) = _spec(colors, l10n);
    final labelText = Text(
      label.toUpperCase(),
      style: catalogMono(colors, color: color),
      softWrap: true,
    );
    return Semantics(
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.hairline, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Flexible(child: labelText),
            ],
          ),
        ),
      ),
    );
  }

  (Color, IconData, String) _spec(TaragColors colors, AppLocalizations l10n) {
    if (record.isPending) {
      return (
        colors.statusPending,
        Icons.cloud_upload_outlined,
        l10n.pendingUpload,
      );
    }
    return switch (record.verificationStatus) {
      'verified' when record.awardedPoints > 0 => (
        colors.statusVerified,
        Icons.verified_outlined,
        '${l10n.verified} · +${record.awardedPoints} pts',
      ),
      'verified' => (
        colors.statusNeutral,
        Icons.check_circle_outline,
        l10n.verifiedNoPoints,
      ),
      'needs_review' => (
        colors.statusReview,
        Icons.schedule_outlined,
        l10n.needsReview,
      ),
      'rejected' => (
        colors.statusError,
        Icons.cancel_outlined,
        l10n.rejected,
      ),
      'not_required' => (
        colors.statusNeutral,
        Icons.bookmark_outline,
        l10n.savedManual,
      ),
      _ => (
        colors.statusNeutral,
        Icons.bookmark_outline,
        record.method == 'manual' ? l10n.savedManual : l10n.verified,
      ),
    };
  }
}

String? trackRecordReason(TrackRecord record) {
  if (record.verificationStatus == 'needs_review') return record.reviewReason;
  if (record.verificationStatus == 'rejected') return record.rejectionCode;
  return null;
}
