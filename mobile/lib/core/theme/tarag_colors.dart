import 'package:material_ui/material_ui.dart';

class TaragColors {
  const TaragColors({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.text,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.accent,
    required this.accentSoft,
    required this.border,
  });

  final bool isDark;
  final Color bg;
  final Color surface;
  final Color text;
  final Color primary;
  final Color onPrimary;
  final Color primarySoft;
  final Color accent;
  final Color accentSoft;
  final Color border;

  /// Deep green foreground slope, dark in both themes.
  Color get ground => isDark ? onPrimary : primary;
  Color get onGround => isDark ? primary : onPrimary;

  /// Illustration only: the sun is the same orange in both themes.
  Color get sunrise => dark.accent;

  static const light = TaragColors(
    isDark: false,
    bg: Color(0xFFF6F4EE),
    surface: Color(0xFFFFFFFF),
    text: Color(0xFF1B2420),
    primary: Color(0xFF1F5E45),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFDDEBE3),
    accent: Color(0xFF9C4708),
    accentSoft: Color(0xFFFBE8D6),
    border: Color(0xFF7C8781),
  );

  static const dark = TaragColors(
    isDark: true,
    bg: Color(0xFF0F1512),
    surface: Color(0xFF18211C),
    text: Color(0xFFEEF2EE),
    primary: Color(0xFF6FC79B),
    onPrimary: Color(0xFF0B1F15),
    primarySoft: Color(0xFF1E3A2C),
    accent: Color(0xFFF2A35E),
    accentSoft: Color(0xFF3A2616),
    border: Color(0xFF7A867F),
  );

  static TaragColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}
