import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/l10n/app_localizations.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final (Color color, IconData icon, String label) = switch (status) {
      'open' => (
        colors.statusVerified,
        Icons.check_circle_outline,
        l10n.statusOpen,
      ),
      'closed' => (
        colors.statusError,
        Icons.cancel_outlined,
        l10n.statusClosed,
      ),
      _ => (
        colors.statusNeutral,
        Icons.help_outline,
        l10n.statusNotRecentlyChecked,
      ),
    };
    final labelText = Text(
      label.toUpperCase(),
      style: catalogMono(colors, color: color),
      softWrap: true,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.hairline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 4),
                if (constraints.maxWidth.isFinite)
                  Flexible(child: labelText)
                else
                  labelText,
              ],
            );
          },
        ),
      ),
    );
  }
}
