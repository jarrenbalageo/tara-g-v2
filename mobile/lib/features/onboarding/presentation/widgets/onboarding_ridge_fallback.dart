import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';

class OnboardingRidgeFallback extends StatelessWidget {
  const OnboardingRidgeFallback({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      width: double.infinity,
      child: CustomPaint(
        painter: _RidgeFallbackPainter(TaragColors.of(context)),
      ),
    );
  }
}

class _RidgeFallbackPainter extends CustomPainter {
  const _RidgeFallbackPainter(this.colors);

  final TaragColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void ridge(Color color, List<Offset> points) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      path.close();
      canvas.drawPath(path, Paint()..color = color);
    }

    ridge(colors.primarySoft, [
      Offset(0, h * 0.68),
      Offset(w * 0.18, h * 0.44),
      Offset(w * 0.36, h * 0.58),
      Offset(w * 0.56, h * 0.33),
      Offset(w * 0.79, h * 0.54),
      Offset(w, h * 0.40),
      Offset(w, h),
      Offset(0, h),
    ]);
    ridge(colors.primary, [
      Offset(0, h * 0.78),
      Offset(w * 0.22, h * 0.58),
      Offset(w * 0.42, h * 0.70),
      Offset(w * 0.62, h * 0.50),
      Offset(w * 0.84, h * 0.66),
      Offset(w, h * 0.56),
      Offset(w, h),
      Offset(0, h),
    ]);
    ridge(colors.text, [
      Offset(0, h * 0.88),
      Offset(w * 0.28, h * 0.72),
      Offset(w * 0.50, h * 0.82),
      Offset(w * 0.72, h * 0.68),
      Offset(w, h * 0.78),
      Offset(w, h),
      Offset(0, h),
    ]);

    final peak = Path()
      ..moveTo(w * 0.56, h * 0.33)
      ..lineTo(w * 0.53, h * 0.40)
      ..lineTo(w * 0.59, h * 0.40)
      ..close();
    canvas.drawPath(peak, Paint()..color = colors.accent);
  }

  @override
  bool shouldRepaint(covariant _RidgeFallbackPainter oldDelegate) {
    return oldDelegate.colors.primarySoft != colors.primarySoft ||
        oldDelegate.colors.primary != colors.primary ||
        oldDelegate.colors.text != colors.text ||
        oldDelegate.colors.accent != colors.accent;
  }
}
