import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/storage/secure_token_store.dart';
import 'package:tarag/l10n/app_localizations.dart';

class AppRouter {
  static const home = '/';

  static Future<bool> isAuthenticated() async {
    if (!getIt.isRegistered<SecureTokenStore>()) return false;
    try {
      final token = await getIt<SecureTokenStore>().read();
      return token != null && token.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => const AuthGuard(child: PlaceholderHomePage()),
    );
  }
}

class AuthGuard extends StatefulWidget {
  const AuthGuard({super.key, required this.child});

  final Widget child;

  @override
  State<AuthGuard> createState() => _AuthGuardState();
}

class _AuthGuardState extends State<AuthGuard> {
  @override
  void initState() {
    super.initState();
    AppRouter.isAuthenticated();
  }

  @override
  Widget build(BuildContext context) {
    // Missing token is unauthenticated; this slice still shows placeholder home.
    return widget.child;
  }
}

class PlaceholderHomePage extends StatelessWidget {
  const PlaceholderHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Center(child: Text(l10n.placeholderHome)),
    );
  }
}
