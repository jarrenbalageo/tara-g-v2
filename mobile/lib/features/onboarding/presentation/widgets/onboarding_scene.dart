import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';

/// Full-screen climb behind onboarding. Step 1 is the valley, 4 the summit.
class OnboardingScene extends StatelessWidget {
  const OnboardingScene({
    super.key,
    required this.step,
    required this.groundHeight,
    this.fromStep,
  });

  final int step;
  final double groundHeight;

  /// When set, the scene climbs from this step on first build.
  final int? fromStep;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final altitude = (step.clamp(1, 4) - 1).toDouble();
    final from = fromStep;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: ExcludeSemantics(
        child: MediaQuery.disableAnimationsOf(context)
            ? AnimatedSwitcher(
                duration: const Duration(milliseconds: 120),
                child: KeyedSubtree(
                  key: ValueKey(altitude),
                  child: _layers(context, altitude, still: true),
                ),
              )
            : TweenAnimationBuilder<double>(
                tween: Tween(
                  begin: from == null ? null : from - 1.0,
                  end: altitude,
                ),
                duration: const Duration(milliseconds: 700),
                curve: const Cubic(0.2, 0, 0, 1),
                builder: (context, value, _) =>
                    _layers(context, value, still: false),
              ),
      ),
    );
  }

  Widget _layers(BuildContext context, double altitude, {required bool still}) {
    final colors = TaragColors.of(context);
    final mist = 1 - altitude / 2;
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(painter: _MountainPainter(colors, altitude)),
        ),
        if (!still && mist > 0)
          Opacity(opacity: mist.clamp(0, 1), child: const _Mist()),
        CustomPaint(painter: _GroundPainter(colors, groundHeight)),
      ],
    );
  }
}

class _MountainPainter extends CustomPainter {
  const _MountainPainter(this.colors, this.altitude);

  final TaragColors colors;
  final double altitude;

  static const _back = [
    Offset(0, .06),
    Offset(.16, .01),
    Offset(.3, .05),
    Offset(.47, -.03),
    Offset(.62, .05),
    Offset(.8, 0),
    Offset(1, .05),
  ];
  static const _far = [
    Offset(0, .02),
    Offset(.14, .07),
    Offset(.3, .01),
    Offset(.42, .06),
    Offset(.66, -.06),
    Offset(.9, .07),
    Offset(1, .03),
  ];
  static const _mid = [
    Offset(0, 0),
    Offset(.2, .06),
    Offset(.4, .02),
    Offset(.58, .08),
    Offset(.8, .01),
    Offset(1, .05),
  ];
  static const _alpenglow = [
    Offset(.66, -.06),
    Offset(.9, .07),
    Offset(.76, .05),
    Offset(.71, .01),
    Offset(.68, .02),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final climbed = altitude / 3;
    _paintSky(canvas, size);
    _paintSun(canvas, size);

    final farColor = _rock(.16, .3);
    _paintRidge(canvas, size, _back, _height(const [.34, .43, .56, .54]), .015,
        _rock(.08, 0));
    final farBase = _height(const [.44, .54, .67, .67]);
    _paintRidge(canvas, size, _far, farBase, .03, farColor);
    canvas.drawPath(
      Path()
        ..addPolygon(
          [for (final p in _alpenglow) _place(p, size, farBase, .03)],
          true,
        ),
      Paint()
        ..color = Color.lerp(
          farColor,
          colors.isDark ? colors.sunrise : colors.accentSoft,
          (colors.isDark ? .35 : .6) * climbed,
        )!,
    );
    _paintRidge(canvas, size, _mid, _height(const [.58, .7, .79, .84]), .05,
        _rock(.28, .6));
  }

  void _paintSky(Canvas canvas, Size size) {
    final top = [
      Color.lerp(colors.bg, colors.primarySoft, .5)!,
      colors.bg,
      Color.lerp(colors.bg, colors.accentSoft, .6)!,
      Color.lerp(colors.bg, colors.primarySoft, .5)!,
    ];
    final horizon = [
      colors.bg,
      colors.accentSoft,
      Color.lerp(colors.accentSoft, colors.sunrise, .3)!,
      Color.lerp(colors.accentSoft, colors.sunrise, .2)!,
    ];
    final sky = Offset.zero & Size(size.width, size.height * .75);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _along(top, (a, b, t) => Color.lerp(a, b, t)!),
            _along(horizon, (a, b, t) => Color.lerp(a, b, t)!),
          ],
        ).createShader(sky),
    );
  }

  void _paintSun(Canvas canvas, Size size) {
    if (altitude <= 0) return;
    final y = _height(const [.8, .64, .57, .36]);
    final center = Offset(size.width * .7, size.height * y);
    final glow = Rect.fromCircle(center: center, radius: size.width * .6);
    final strength = .35 * (altitude / 2).clamp(0, 1);
    canvas.drawOval(
      glow,
      Paint()
        ..shader = RadialGradient(
          colors: [
            colors.sunrise.withValues(alpha: strength),
            colors.sunrise.withValues(alpha: 0),
          ],
        ).createShader(glow),
    );
    canvas.drawCircle(
      center,
      size.width * .13,
      Paint()..color = colors.sunrise,
    );
  }

  void _paintRidge(
    Canvas canvas,
    Size size,
    List<Offset> contour,
    double base,
    double parallax,
    Color color,
  ) {
    final points = [
      for (final p in contour) _place(p, size, base, parallax),
      Offset(size.width * 1.2, size.height),
      Offset(-size.width * .2, size.height),
    ];
    canvas.drawPath(
      Path()..addPolygon(points, true),
      Paint()..color = color,
    );
  }

  /// Ridges are drawn wider than the screen so parallax never shows an edge.
  Offset _place(Offset p, Size size, double base, double parallax) => Offset(
        (p.dx * 1.25 - .05 - parallax * altitude) * size.width,
        (base + p.dy) * size.height,
      );

  Color _rock(double light, double dark) => Color.lerp(
        colors.primarySoft,
        colors.ground,
        colors.isDark ? dark : light,
      )!;

  double _height(List<double> stops) =>
      _along(stops, (a, b, t) => lerpDouble(a, b, t)!);

  /// Interpolates per-step values at the current altitude.
  T _along<T>(List<T> stops, T Function(T a, T b, double t) lerp) {
    final i = altitude.floor().clamp(0, stops.length - 2);
    return lerp(stops[i], stops[i + 1], altitude - i);
  }

  @override
  bool shouldRepaint(_MountainPainter old) =>
      old.altitude != altitude || old.colors != colors;
}

/// Foreground slope that carries the main action.
class _GroundPainter extends CustomPainter {
  const _GroundPainter(this.colors, this.height);

  final TaragColors colors;
  final double height;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final y = size.height - height;
    final paint = Paint()..color = colors.ground;
    canvas.drawPath(
      Path()
        ..moveTo(0, y + 20)
        ..cubicTo(w * .2, y, w * .38, y + 2, w * .55, y + 16)
        ..cubicTo(w * .7, y + 28, w * .85, y + 20, w, y + 4)
        ..lineTo(w, size.height)
        ..lineTo(0, size.height)
        ..close(),
      paint,
    );
    for (final (x, tall) in const [(.84, 24.0), (.89, 34.0), (.94, 26.0)]) {
      canvas.drawPath(
        Path()
          ..moveTo(w * x, y + 18 - tall)
          ..lineTo(w * x + tall * .28, y + 24)
          ..lineTo(w * x - tall * .28, y + 24)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_GroundPainter old) =>
      old.height != height || old.colors != colors;
}

class _Mist extends StatefulWidget {
  const _Mist();

  @override
  State<_Mist> createState() => _MistState();
}

class _MistState extends State<_Mist> with SingleTickerProviderStateMixin {
  late final _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat(reverse: true);

  late final _offset = Tween(
    begin: const Offset(-.12, 0),
    end: const Offset(.12, 0),
  ).animate(CurvedAnimation(parent: _drift, curve: Curves.easeInOut));

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return SlideTransition(
      position: _offset,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _MistPainter(
            colors.isDark
                ? Color.lerp(colors.primarySoft, colors.text, .12)!
                : colors.bg,
          ),
        ),
      ),
    );
  }
}

class _MistPainter extends CustomPainter {
  const _MistPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (x, y, width) in const [(.25, .52, 1.1), (.8, .64, 1.3)]) {
      final rect = Rect.fromCenter(
        center: Offset(size.width * x, size.height * y),
        width: size.width * width,
        height: size.height * .13,
      );
      // Gradients instead of blur keep this cheap on low-end Android.
      canvas
        ..save()
        ..translate(rect.center.dx, rect.center.dy)
        ..scale(1, rect.height / rect.width);
      final circle = Rect.fromCircle(
        center: Offset.zero,
        radius: rect.width / 2,
      );
      canvas
        ..drawOval(
          circle,
          Paint()
            ..shader = RadialGradient(
              colors: [color.withValues(alpha: .6), color.withValues(alpha: 0)],
            ).createShader(circle),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_MistPainter old) => old.color != color;
}
