import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';

class CatalogGlassCard extends StatelessWidget {
  const CatalogGlassCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final radius = BorderRadius.circular(24);
    final content = DecoratedBox(
      decoration: BoxDecoration(
        color: reducedMotion ? colors.surface : colors.glassFill,
        borderRadius: radius,
        border: Border.all(
          color: reducedMotion ? colors.hairline : colors.glassBorder,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
    if (reducedMotion) return content;
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: content,
      ),
    );
  }
}
