import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/l10n/app_localizations.dart';

/// Small trail that fills toward a peak as steps complete.
class OnboardingStepIndicator extends StatelessWidget {
  const OnboardingStepIndicator({super.key, required this.step});

  static const _steps = 3;

  final int step;

  @override
  Widget build(BuildContext context) {
    final current = step.clamp(1, _steps);
    return Semantics(
      key: const Key('onboarding-step-indicator'),
      label: AppLocalizations.of(context).stepOf(current, _steps),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: (current - 1) / (_steps - 1)),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 700),
        curve: const Cubic(0.2, 0, 0, 1),
        builder: (context, progress, _) => CustomPaint(
          size: const Size(88, 20),
          painter: _MarkerPainter(TaragColors.of(context), progress),
        ),
      ),
    );
  }
}

class _MarkerPainter extends CustomPainter {
  const _MarkerPainter(this.colors, this.progress);

  final TaragColors colors;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 6.0;
    final right = size.width - 10;
    final y = size.height - 6;
    final x = left + (right - left) * progress;
    final line = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(Offset(left, y), Offset(right, y), line..color = colors.border)
      ..drawPath(
        Path()
          ..moveTo(right - 9, y + 1.5)
          ..lineTo(right, y - 13)
          ..lineTo(right + 9, y + 1.5)
          ..close(),
        Paint()..color = progress >= 1 ? colors.primary : colors.border,
      )
      ..drawLine(Offset(left, y), Offset(x, y), line..color = colors.primary);
    if (progress < 1) {
      canvas.drawCircle(Offset(x, y), 6, Paint()..color = colors.primary);
    }
  }

  @override
  bool shouldRepaint(_MarkerPainter old) =>
      old.progress != progress || old.colors != colors;
}
