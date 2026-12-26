import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/theme/tarag_theme.dart';

void main() {
  test('light tokens match the onboarding spec', () {
    expect(TaragColors.light.bg, const Color(0xFFF6F4EE));
    expect(TaragColors.light.text, const Color(0xFF1B2420));
    expect(TaragColors.light.primary, const Color(0xFF1F5E45));
    expect(TaragColors.light.onPrimary, const Color(0xFFFFFFFF));
    expect(TaragColors.light.primarySoft, const Color(0xFFDDEBE3));
    expect(TaragColors.light.accent, const Color(0xFF9C4708));
  });

  test('dark tokens match the onboarding spec', () {
    expect(TaragColors.dark.bg, const Color(0xFF0F1512));
    expect(TaragColors.dark.text, const Color(0xFFEEF2EE));
    expect(TaragColors.dark.primary, const Color(0xFF6FC79B));
    expect(TaragColors.dark.onPrimary, const Color(0xFF0B1F15));
    expect(TaragColors.dark.primarySoft, const Color(0xFF1E3A2C));
    expect(TaragColors.dark.accent, const Color(0xFFF2A35E));
  });

  test('themes use token backgrounds', () {
    expect(TaragTheme.light().scaffoldBackgroundColor, TaragColors.light.bg);
    expect(TaragTheme.dark().scaffoldBackgroundColor, TaragColors.dark.bg);
  });
}
