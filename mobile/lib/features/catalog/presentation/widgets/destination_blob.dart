import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';

class DestinationBlob extends StatelessWidget {
  const DestinationBlob({
    super.key,
    required this.destinationId,
    this.width = 72,
    this.height = 72,
  });

  final String destinationId;
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(
              constraints.maxWidth.isFinite ? constraints.maxWidth : 72,
              height,
            );
            return ClipPath(
              clipper: _BlobClipper(destinationId.hashCode.abs() % 6, size),
              child: CustomPaint(
                foregroundPainter: _ContourPainter(colors.contour),
                child: ColoredBox(color: colors.sunken),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BlobClipper extends CustomClipper<Path> {
  _BlobClipper(this.index, this.size);

  final int index;
  final Size size;

  @override
  Path getClip(Size size) {
    return _blob(index).transform(
      Matrix4.diagonal3Values(size.width / 100, size.height / 100, 1).storage,
    );
  }

  @override
  bool shouldReclip(covariant _BlobClipper oldClipper) {
    return oldClipper.index != index || oldClipper.size != size;
  }
}

class _ContourPainter extends CustomPainter {
  _ContourPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final center = Offset(size.width / 2, size.height / 2);
    for (final scale in const [0.72, 0.50, 0.28]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: size.width * scale,
          height: size.height * scale,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ContourPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

Path _blob(int index) {
  switch (index % 6) {
    case 0:
      return Path()
        ..moveTo(50, 4)
        ..cubicTo(78, 6, 96, 28, 94, 54)
        ..cubicTo(92, 82, 70, 98, 46, 96)
        ..cubicTo(20, 94, 4, 72, 8, 46)
        ..cubicTo(12, 20, 28, 2, 50, 4)
        ..close();
    case 1:
      return Path()
        ..moveTo(18, 28)
        ..cubicTo(28, 6, 72, 4, 88, 26)
        ..cubicTo(102, 46, 96, 78, 74, 90)
        ..cubicTo(50, 104, 16, 92, 8, 66)
        ..cubicTo(2, 46, 8, 40, 18, 28)
        ..close();
    case 2:
      return Path()
        ..moveTo(22, 12)
        ..cubicTo(48, 2, 86, 10, 92, 36)
        ..cubicTo(98, 62, 84, 92, 54, 94)
        ..cubicTo(24, 96, 4, 74, 8, 46)
        ..cubicTo(10, 26, 12, 18, 22, 12)
        ..close();
    case 3:
      return Path()
        ..moveTo(58, 6)
        ..cubicTo(86, 10, 98, 38, 90, 64)
        ..cubicTo(82, 90, 50, 100, 28, 88)
        ..cubicTo(6, 76, 2, 44, 16, 24)
        ..cubicTo(28, 8, 40, 4, 58, 6)
        ..close();
    case 4:
      return Path()
        ..moveTo(50, 8)
        ..cubicTo(70, 8, 94, 30, 90, 56)
        ..cubicTo(86, 84, 62, 96, 40, 90)
        ..cubicTo(16, 84, 6, 58, 14, 34)
        ..cubicTo(20, 16, 34, 8, 50, 8)
        ..close();
    default:
      return Path()..addOval(const Rect.fromLTWH(6, 6, 88, 88));
  }
}
