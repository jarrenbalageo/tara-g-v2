import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';

class ClimbChip extends StatelessWidget {
  const ClimbChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.peaks = 0,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Difficulty glyph: 1 minor, 2 major, 3 technical.
  final int peaks;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final foreground = selected ? colors.onPrimary : colors.text;
    return AnimatedScale(
      scale: selected ? 1.04 : 1,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 200),
      curve: const Cubic(0.34, 1.56, 0.64, 1),
      child: FilterChip(
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        color: WidgetStatePropertyAll(
          selected ? colors.primary : colors.surface,
        ),
        side: BorderSide(color: selected ? colors.primary : colors.border),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (peaks > 0) ...[
              CustomPaint(
                size: Size(8.0 + peaks * 6, 12),
                painter: _PeaksPainter(peaks, foreground),
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                softWrap: true,
                overflow: TextOverflow.visible,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PeaksPainter extends CustomPainter {
  const _PeaksPainter(this.count, this.color);

  final int count;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / (count + .5);
    final paint = Paint()..color = color;
    for (var i = 0; i < count; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(step * i, size.height)
          ..lineTo(step * (i + .7), size.height * (i.isEven ? .1 : .3))
          ..lineTo(step * (i + 1.4), size.height)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_PeaksPainter old) =>
      old.count != count || old.color != color;
}
