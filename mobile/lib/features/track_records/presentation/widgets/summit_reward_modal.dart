import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/widgets/tarag_network_image.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/features/track_records/domain/entities/track_record.dart';
import 'package:tarag/l10n/app_localizations.dart';

class SummitRewardModal extends StatelessWidget {
  const SummitRewardModal({super.key, required this.record});

  final TrackRecord record;

  static Future<void> show(BuildContext context, TrackRecord record) {
    return showDialog<void>(
      context: context,
      builder: (_) => SummitRewardModal(record: record),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final name = record.destinationName;
    final points = record.awardedPoints;

    return Dialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.hairline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TaragNetworkImage(
              imageUrl: null,
              width: double.infinity,
              height: 140,
              borderRadius: BorderRadius.all(Radius.circular(16)),
              placeholderIconSize: 36,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: colors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.summitVerified.toUpperCase(),
                  style: catalogMono(colors, color: colors.ink),
                ),
              ],
            ),
            if (name != null && name.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(name, style: Theme.of(context).textTheme.titleLarge),
            ],
            const SizedBox(height: 12),
            if (reduceMotion)
              _PointsDisplay(points: points, colors: colors)
            else
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: points),
                duration: const Duration(milliseconds: 700),
                curve: const Cubic(0.34, 1.56, 0.64, 1),
                builder: (context, value, _) =>
                    _PointsDisplay(points: value, colors: colors),
              ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.done),
            ),
          ],
        ),
      ),
    );
  }
}

class _PointsDisplay extends StatelessWidget {
  const _PointsDisplay({required this.points, required this.colors});

  final int points;
  final TaragColors colors;

  @override
  Widget build(BuildContext context) {
    return Text(
      '+$points pts',
      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
        color: colors.ink,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
