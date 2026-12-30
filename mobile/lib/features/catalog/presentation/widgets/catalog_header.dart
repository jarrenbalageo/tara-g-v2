import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';

class CatalogHeader extends StatelessWidget {
  const CatalogHeader({
    super.key,
    required this.primary,
    required this.secondary,
  });

  final String primary;
  final String secondary;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final display = Theme.of(context).textTheme.displayMedium!;
    return Semantics(
      header: true,
      label: '$primary $secondary',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            primary,
            style: display.copyWith(
              color: colors.ink,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            secondary,
            style: display.copyWith(
              color: colors.inkMuted,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
