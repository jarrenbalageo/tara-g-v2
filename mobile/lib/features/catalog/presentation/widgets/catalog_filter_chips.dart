import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/l10n/app_localizations.dart';

class CatalogFilterChips extends StatelessWidget {
  const CatalogFilterChips({
    super.key,
    required this.category,
    required this.difficulty,
    required this.onCategory,
    required this.onDifficulty,
  });

  final String? category;
  final String? difficulty;
  final ValueChanged<String?> onCategory;
  final ValueChanged<String?> onDifficulty;

  static const _categories = <String?>[
    null,
    'peak',
    'trail',
    'camp',
    'viewpoint',
    'waterfall',
    'landmark',
  ];
  static const _difficulties = <String?>[null, 'minor', 'major', 'technical'];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        _DifficultyFilterButton(
          difficulty: difficulty,
          onTap: () => _openDifficultySheet(context),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < _categories.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  CatalogFilterChip(
                    icon: catalogCategoryIcon(_categories[i]),
                    label: _categories[i] == null
                        ? l10n.allCategories
                        : catalogCategoryLabel(l10n, _categories[i]!),
                    selected: category == _categories[i],
                    onTap: () => onCategory(_categories[i]),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openDifficultySheet(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.hairline,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.difficulty,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < _difficulties.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _DifficultyOption(
                    value: _difficulties[i],
                    label: _difficulties[i] == null
                        ? l10n.allDifficulties
                        : catalogDifficultyLabel(l10n, _difficulties[i]!),
                    selected: difficulty == _difficulties[i],
                    onTap: () {
                      onDifficulty(_difficulties[i]);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DifficultyFilterButton extends StatelessWidget {
  const _DifficultyFilterButton({
    required this.difficulty,
    required this.onTap,
  });

  final String? difficulty;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final active = difficulty != null;
    final label = active
        ? '${l10n.difficulty}: ${catalogDifficultyLabel(l10n, difficulty!)}'
        : l10n.difficulty;
    final radius = BorderRadius.circular(14);
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: Tooltip(
        message: l10n.difficulty,
        child: Material(
          color: colors.pill,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(Icons.tune, size: 20, color: colors.onPill),
                  if (active)
                    Positioned(
                      top: 9,
                      right: 9,
                      child: Container(
                        key: const Key('difficulty-filter-active-dot'),
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: colors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DifficultyOption extends StatelessWidget {
  const _DifficultyOption({
    required this.value,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String? value;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final peaks = switch (value) {
      'minor' => 1,
      'major' => 2,
      'technical' => 3,
      _ => 0,
    };
    final radius = BorderRadius.circular(14);
    final foreground = selected ? colors.onPill : colors.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.pill : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? colors.pill : colors.border,
            width: 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  if (peaks == 0)
                    Icon(Icons.apps, size: 18, color: foreground)
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < peaks; i++)
                          Icon(Icons.terrain, size: 16, color: foreground),
                      ],
                    ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(color: foreground),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CatalogFilterChip extends StatelessWidget {
  const CatalogFilterChip({
    super.key,
    this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData? icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 120);
    final radius = BorderRadius.circular(14);
    final foreground = selected ? colors.onPill : colors.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: AnimatedContainer(
              duration: duration,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: selected ? colors.pill : colors.surface,
                borderRadius: radius,
                border: Border.all(
                  color: selected ? colors.pill : colors.border,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: foreground),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(color: foreground),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

IconData catalogCategoryIcon(String? category) {
  return switch (category) {
    'peak' => Icons.terrain,
    'trail' => Icons.route,
    'camp' => Icons.cabin,
    'viewpoint' => Icons.landscape,
    'waterfall' => Icons.water,
    'landmark' => Icons.place,
    _ => Icons.apps,
  };
}
