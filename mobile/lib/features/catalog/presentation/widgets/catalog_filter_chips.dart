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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FilterRow(
          values: _categories,
          selected: category,
          labelFor: (value) => value == null
              ? l10n.allCategories
              : catalogCategoryLabel(l10n, value),
          onSelected: onCategory,
        ),
        const SizedBox(height: 8),
        _FilterRow(
          values: _difficulties,
          selected: difficulty,
          labelFor: (value) => value == null
              ? l10n.allDifficulties
              : catalogDifficultyLabel(l10n, value),
          onSelected: onDifficulty,
        ),
      ],
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.values,
    required this.selected,
    required this.labelFor,
    required this.onSelected,
  });

  final List<String?> values;
  final String? selected;
  final String Function(String? value) labelFor;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < values.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _FilterChip(
              label: labelFor(values[i]),
              selected: selected == values[i],
              onTap: () => onSelected(values[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 120);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: AnimatedContainer(
              duration: duration,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: selected ? colors.pill : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: selected ? colors.pill : colors.border,
                  width: 1,
                ),
              ),
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: selected ? colors.onPill : colors.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
