import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/theme/tarag_theme.dart';

void main() {
  test('light tokens match the onboarding spec', () {
    expect(TaragColors.light.bg, const Color(0xFFF4F0ED));
    expect(TaragColors.light.ink, const Color(0xFF12110E));
    expect(TaragColors.light.pill, const Color(0xFF171717));
    expect(TaragColors.light.onPill, const Color(0xFFF4F0ED));
    expect(TaragColors.light.sunken, const Color(0xFFEAE6E2));
    expect(TaragColors.light.accent, const Color(0xFFF683F6));
  });

  test('dark tokens match the onboarding spec', () {
    expect(TaragColors.dark.bg, const Color(0xFF12110F));
    expect(TaragColors.dark.ink, const Color(0xFFF4F0ED));
    expect(TaragColors.dark.pill, const Color(0xFFF4F0ED));
    expect(TaragColors.dark.onPill, const Color(0xFF12110E));
    expect(TaragColors.dark.sunken, const Color(0xFF0C0B0A));
    expect(TaragColors.dark.accent, const Color(0xFFF683F6));
  });

  test('themes use token backgrounds', () {
    expect(TaragTheme.light().scaffoldBackgroundColor, TaragColors.light.bg);
    expect(TaragTheme.dark().scaffoldBackgroundColor, TaragColors.dark.bg);
  });

  test('statusError tokens match the login design pass', () {
    expect(TaragColors.light.statusError, const Color(0xFF7E3B36));
    expect(TaragColors.dark.statusError, const Color(0xFFE0A09A));
  });

  test('statusVerified and statusNeutral match the catalog design pass', () {
    expect(TaragColors.light.statusVerified, const Color(0xFF3F5E4A));
    expect(TaragColors.dark.statusVerified, const Color(0xFF9DB8A4));
    expect(TaragColors.light.statusNeutral, const Color(0xFF5C5B59));
    expect(TaragColors.dark.statusNeutral, const Color(0xFFB5B1AC));
  });

  test('glassFill and glassBorder match §3.6 contrast-safe tokens', () {
    expect(TaragColors.light.glassFill, const Color(0xE6F4F0ED));
    expect(TaragColors.dark.glassFill, const Color(0xD91C1B19));
    expect(TaragColors.light.glassBorder, const Color(0x99FFFFFF));
    expect(TaragColors.dark.glassBorder, const Color(0x24FFFFFF));
  });

  test('themes expose the editorial type scale and pill buttons', () {
    final light = TaragTheme.light();
    expect(light.colorScheme.error, TaragColors.light.statusError);
    expect(light.textTheme.displayMedium?.fontSize, 40);
    expect(light.textTheme.displayMedium?.height, 44 / 40);
    expect(light.textTheme.headlineMedium?.fontSize, 28);
    expect(light.textTheme.bodyLarge?.fontSize, 16);
    expect(light.textTheme.labelLarge?.fontSize, 14);
    final filled = light.filledButtonTheme.style!;
    expect(filled.backgroundColor?.resolve({}), TaragColors.light.pill);
    expect(filled.foregroundColor?.resolve({}), TaragColors.light.onPill);
    expect(
      filled.backgroundColor?.resolve({WidgetState.disabled}),
      TaragColors.light.sunken,
    );
    expect(filled.minimumSize?.resolve({}), const Size.fromHeight(48));
    expect(filled.shape?.resolve({}), isA<StadiumBorder>());
    final outlined = light.outlinedButtonTheme.style!;
    expect(outlined.foregroundColor?.resolve({}), TaragColors.light.ink);
    expect(outlined.side?.resolve({})?.color, TaragColors.light.border);
    expect(light.appBarTheme.scrolledUnderElevation, 0);
  });
}
