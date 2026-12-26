import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';

class TaragTheme {
  static ThemeData light() => _theme(TaragColors.light, Brightness.light);

  static ThemeData dark() => _theme(TaragColors.dark, Brightness.dark);

  static ThemeData _theme(TaragColors colors, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.pill,
      onPrimary: colors.onPill,
      secondary: colors.accentInk,
      onSecondary: colors.isDark ? colors.onPill : colors.surface,
      error: colors.isDark ? const Color(0xFFE0A09A) : const Color(0xFF7E3B36),
      onError: colors.isDark ? colors.onPill : colors.surface,
      surface: colors.bg,
      onSurface: colors.ink,
    );
    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.bg,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.bg,
        foregroundColor: colors.ink,
        elevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.pill,
          foregroundColor: colors.onPill,
        ),
      ),
    );
  }
}
