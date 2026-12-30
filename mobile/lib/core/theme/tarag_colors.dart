import 'package:material_ui/material_ui.dart';

class TaragColors {
  const TaragColors({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.sunken,
    required this.ink,
    required this.inkMuted,
    required this.pill,
    required this.onPill,
    required this.accent,
    required this.accentInk,
    required this.contour,
    required this.hairline,
    required this.border,
    required this.statusError,
    required this.statusVerified,
    required this.statusPending,
    required this.statusReview,
    required this.statusNeutral,
    required this.glassFill,
    required this.glassBorder,
  });

  final bool isDark;
  final Color bg;
  final Color surface;
  final Color sunken;
  final Color ink;
  final Color inkMuted;
  final Color pill;
  final Color onPill;
  final Color accent;
  final Color accentInk;
  final Color contour;
  final Color hairline;
  final Color border;
  final Color statusError;
  final Color statusVerified;
  final Color statusPending;
  final Color statusReview;
  final Color statusNeutral;
  final Color glassFill;
  final Color glassBorder;

  Color get text => ink;

  /// Dark slope in both themes so Continue stays readable on the ground.
  Color get ground => isDark ? sunken : pill;
  Color get onGround => isDark ? ink : onPill;

  static const light = TaragColors(
    isDark: false,
    bg: Color(0xFFF4F0ED),
    surface: Color(0xFFFBFAF8),
    sunken: Color(0xFFEAE6E2),
    ink: Color(0xFF12110E),
    inkMuted: Color(0xFF5C5B59),
    pill: Color(0xFF171717),
    onPill: Color(0xFFF4F0ED),
    accent: Color(0xFFF683F6),
    accentInk: Color(0xFF944B94),
    contour: Color(0xFFE6E2DF),
    hairline: Color(0xFFCFCBC8),
    border: Color(0xFF85827E),
    statusError: Color(0xFF7E3B36),
    statusVerified: Color(0xFF3F5E4A),
    statusPending: Color(0xFF6B5426),
    statusReview: Color(0xFF3E5266),
    statusNeutral: Color(0xFF5C5B59),
    glassFill: Color(0xE6F4F0ED),
    glassBorder: Color(0x99FFFFFF),
  );

  static const dark = TaragColors(
    isDark: true,
    bg: Color(0xFF12110F),
    surface: Color(0xFF1C1B19),
    sunken: Color(0xFF0C0B0A),
    ink: Color(0xFFF4F0ED),
    inkMuted: Color(0xFFB5B1AC),
    pill: Color(0xFFF4F0ED),
    onPill: Color(0xFF12110E),
    accent: Color(0xFFF683F6),
    accentInk: Color(0xFFF2A6F1),
    contour: Color(0xFF242220),
    hairline: Color(0xFF34322F),
    border: Color(0xFF7A7671),
    statusError: Color(0xFFE0A09A),
    statusVerified: Color(0xFF9DB8A4),
    statusPending: Color(0xFFD2BC8C),
    statusReview: Color(0xFFA6B8C9),
    statusNeutral: Color(0xFFB5B1AC),
    glassFill: Color(0xD91C1B19),
    glassBorder: Color(0x24FFFFFF),
  );

  static TaragColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}
