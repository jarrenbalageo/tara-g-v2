import 'package:material_ui/material_ui.dart';
import 'package:tarag/l10n/app_localizations.dart';

class PlaceholderAuthPage extends StatelessWidget {
  const PlaceholderAuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.register),
            Text(l10n.signIn),
          ],
        ),
      ),
    );
  }
}
