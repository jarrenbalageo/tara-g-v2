import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';

/// The core loop as a trail read from the bottom up, nearest word largest.
class ClimbWaypoints extends StatelessWidget {
  const ClimbWaypoints({super.key, required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        reverse: true,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: still ? 1 : 0, end: 1),
            duration: const Duration(milliseconds: 1200),
            builder: (context, t, _) => Column(
              verticalDirection: VerticalDirection.up,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, label) in labels.indexed)
                  _Waypoint(
                    index: i,
                    count: labels.length,
                    label: label,
                    progress: Interval(
                      i * .2,
                      i * .2 + .4,
                      curve: Curves.easeOutCubic,
                    ).transform(t),
                    // Segments run back to back so the line never breaks.
                    trail: Interval(i * .2, i * .2 + .2).transform(t),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Waypoint extends StatelessWidget {
  const _Waypoint({
    required this.index,
    required this.count,
    required this.label,
    required this.progress,
    required this.trail,
  });

  final int index;
  final int count;
  final String label;
  final double progress;
  final double trail;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return CustomPaint(
      painter: _TrailPainter(
        trailColor: colors.inkMuted,
        markerColor: colors.accent,
        index: index,
        count: count,
        progress: progress,
        trail: trail,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(80, 12, 24, 12),
        child: Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - progress)),
            child: Semantics(
              sortKey: OrdinalSortKey(index.toDouble()),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 40 - index * 5,
                    height: 1.2,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -.4,
                    color: colors.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  const _TrailPainter({
    required this.trailColor,
    required this.markerColor,
    required this.index,
    required this.count,
    required this.progress,
    required this.trail,
  });

  final Color trailColor;
  final Color markerColor;
  final int index;
  final int count;
  final double progress;
  final double trail;

  static const _bends = [30.0, 52.0, 36.0, 50.0];

  double _x(int i) => _bends[i % _bends.length];

  @override
  void paint(Canvas canvas, Size size) {
    if (trail <= 0) return;
    final x = _x(index);
    final y = size.height / 2;
    final path = Path();
    if (index == 0) {
      path.moveTo(x, y);
    } else {
      path
        ..moveTo((_x(index - 1) + x) / 2, size.height)
        ..quadraticBezierTo(x, size.height * .75, x, y);
    }
    if (index < count - 1) {
      path.quadraticBezierTo(
        x,
        size.height * .25,
        (x + _x(index + 1)) / 2,
        0,
      );
    }
    final line = Paint()
      ..color = trailColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * trail), line);
    }
    canvas.drawCircle(
      Offset(x, y),
      (8 - index) * progress,
      Paint()..color = markerColor,
    );
  }

  @override
  bool shouldRepaint(_TrailPainter old) =>
      old.progress != progress ||
      old.trail != trail ||
      old.trailColor != trailColor ||
      old.markerColor != markerColor;
}
