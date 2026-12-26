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
}
