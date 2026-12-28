import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/l10n/app_localizations.dart';

class DifficultyChip extends StatelessWidget {
  const DifficultyChip({super.key, required this.difficulty});

  final String difficulty;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final peaks = switch (difficulty) {
      'minor' => 1,
      'major' => 2,
      'technical' => 3,
      _ => 0,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.sunken,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            for (var i = 0; i < peaks; i++)
              Icon(Icons.terrain, size: 14, color: colors.ink),
            Text(
              catalogDifficultyLabel(l10n, difficulty).toUpperCase(),
              style: catalogMono(colors, color: colors.ink),
            ),
          ],
        ),
      ),
    );
  }
}
