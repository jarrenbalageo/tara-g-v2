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
      error: colors.statusError,
      onError: colors.isDark ? colors.onPill : colors.surface,
      surface: colors.bg,
      onSurface: colors.ink,
    );
    const labelLarge = TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w500,
    );
    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.bg,
      textTheme: TextTheme(
        displayMedium: TextStyle(
          fontSize: 40,
          height: 44 / 40,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.4,
          color: colors.ink,
        ),
        headlineMedium: TextStyle(
          fontSize: 28,
          height: 34 / 28,
          fontWeight: FontWeight.w500,
          color: colors.ink,
        ),
        titleMedium: TextStyle(
          fontSize: 20,
          height: 26 / 20,
          fontWeight: FontWeight.w500,
          color: colors.ink,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          height: 24 / 16,
          fontWeight: FontWeight.w400,
          color: colors.ink,
        ),
        labelLarge: labelLarge,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.bg,
        foregroundColor: colors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.pill,
          foregroundColor: colors.onPill,
          disabledBackgroundColor: colors.sunken,
          disabledForegroundColor: colors.inkMuted,
          minimumSize: const Size.fromHeight(48),
          shape: const StadiumBorder(),
          textStyle: labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.ink,
          disabledForegroundColor: colors.inkMuted,
          side: BorderSide(color: colors.border),
          minimumSize: const Size.fromHeight(48),
          shape: const StadiumBorder(),
          textStyle: labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.ink,
          disabledForegroundColor: colors.inkMuted,
          minimumSize: const Size(48, 48),
          textStyle: labelLarge,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.pill,
        contentTextStyle: labelLarge.copyWith(color: colors.onPill),
        behavior: SnackBarBehavior.floating,
        shape: const StadiumBorder(),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colors.pill;
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(colors.onPill),
        side: BorderSide(color: colors.border, width: 1.5),
      ),
    );
  }
}
