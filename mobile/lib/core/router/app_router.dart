import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/storage/secure_token_store.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/usecases/load_onboarding_draft.dart';
import 'package:tarag/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:tarag/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:tarag/features/onboarding/presentation/pages/placeholder_auth_page.dart';

class AppRouter {
  static const home = '/';
  static const auth = '/auth';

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
    switch (settings.name) {
      case auth:
        // Fade so the climb reads as one scene across both pages.
        return PageRouteBuilder<void>(
          settings: settings,
          pageBuilder: (_, _, _) => const PlaceholderAuthPage(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        );
      case home:
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const _OnboardingLaunch(),
        );
    }
  }
}

class _OnboardingLaunch extends StatefulWidget {
  const _OnboardingLaunch();

  @override
  State<_OnboardingLaunch> createState() => _OnboardingLaunchState();
}

class _OnboardingLaunchState extends State<_OnboardingLaunch> {
  late final Future<OnboardingDraft?> _draft = _load();

  Future<OnboardingDraft?> _load() async {
    try {
      return await getIt<LoadOnboardingDraft>()();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<OnboardingDraft?>(
      future: _draft,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: SizedBox.shrink());
        }
        final draft = snapshot.data;
        if (draft != null && draft.completedLocally) {
          return const PlaceholderAuthPage();
        }
        return BlocProvider(
          create: (_) {
            final cubit = getIt<OnboardingCubit>();
            if (draft != null) cubit.adopt(draft);
            return cubit..restore();
          },
          child: const OnboardingPage(),
        );
      },
    );
  }
}
