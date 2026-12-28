import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/l10n/app_localizations.dart';

TextStyle catalogMono(TaragColors colors, {Color? color}) {
  return TextStyle(
    fontFamily: 'monospace',
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.96,
    color: color ?? colors.inkMuted,
  );
}

String catalogDateLabel(AppLocalizations l10n, String? iso) {
  if (iso == null || iso.isEmpty) return l10n.unknownValue;
  return iso.length >= 10 ? iso.substring(0, 10) : iso;
}

String catalogCategoryLabel(AppLocalizations l10n, String value) {
  return switch (value) {
    'peak' => l10n.peak,
    'trail' => l10n.trail,
    'camp' => l10n.camp,
    'viewpoint' => l10n.viewpoint,
    'waterfall' => l10n.waterfall,
    'landmark' => l10n.landmark,
    _ => value.isEmpty ? l10n.unknownValue : value,
  };
}

String catalogDifficultyLabel(AppLocalizations l10n, String value) {
  return switch (value) {
    'minor' => l10n.minor,
    'major' => l10n.major,
    'technical' => l10n.technical,
    _ => value.isEmpty ? l10n.unknownValue : value,
  };
}
