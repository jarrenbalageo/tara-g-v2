import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';

/// Shared network image with a consistent offline / error / empty placeholder.
class TaragNetworkImage extends StatelessWidget {
  const TaragNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    this.placeholderIcon = Icons.landscape_outlined,
    this.placeholderIconSize = 32,
    this.semanticLabel,
  });

  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadiusGeometry borderRadius;
  final IconData placeholderIcon;
  final double placeholderIconSize;
  final String? semanticLabel;

  Widget _placeholder() {
    return TaragImagePlaceholder(
      width: width,
      height: height,
      borderRadius: borderRadius,
      icon: placeholderIcon,
      iconSize: placeholderIconSize,
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    if (url == null || url.isEmpty) {
      return _placeholder();
    }
    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        semanticLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _placeholder();
        },
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      ),
    );
  }
}

/// Shared image placeholder used for missing, loading, and failed images.
class TaragImagePlaceholder extends StatelessWidget {
  const TaragImagePlaceholder({
    super.key,
    this.width,
    this.height,
    this.borderRadius = BorderRadius.zero,
    this.icon = Icons.landscape_outlined,
    this.iconSize = 32,
  });

  final double? width;
  final double? height;
  final BorderRadiusGeometry borderRadius;
  final IconData icon;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: borderRadius,
        child: SizedBox(
          width: width,
          height: height,
          child: CustomPaint(
            painter: _PlaceholderContourPainter(
              fill: colors.sunken,
              contour: colors.contour,
            ),
            child: Center(
              child: Icon(
                icon,
                size: iconSize,
                color: colors.inkMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceholderContourPainter extends CustomPainter {
  const _PlaceholderContourPainter({
    required this.fill,
    required this.contour,
  });

  final Color fill;
  final Color contour;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = fill);
    final stroke = Paint()
      ..color = contour
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final w = size.width;
    final h = size.height;
    for (final yFactor in const [0.35, 0.58, 0.78]) {
      final y = h * yFactor;
      final path = Path()
        ..moveTo(0, y)
        ..cubicTo(
          w * 0.28,
          y - h * 0.14,
          w * 0.62,
          y + h * 0.12,
          w,
          y - h * 0.06,
        );
      canvas.drawPath(path, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _PlaceholderContourPainter oldDelegate) {
    return oldDelegate.fill != fill || oldDelegate.contour != contour;
  }
}
