import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/l10n/app_localizations.dart';

class PrivacyNoticePage extends StatelessWidget {
  const PrivacyNoticePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = TaragColors.of(context);
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(title: Text(l10n.privacyNotice)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            l10n.consentBody,
            style: TextStyle(color: colors.text, fontSize: 16, height: 1.5),
          ),
        ),
      ),
    );
  }
}
