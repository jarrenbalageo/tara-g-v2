import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';
import 'package:tarag/core/bloc/app_bloc_observer.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/offline/sync_coordinator.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/core/theme/tarag_theme.dart';
import 'package:tarag/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:tarag/l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  switch (await RiveNative.init()) {
    case RiveNativeReady():
    case RiveRendererUnavailable():
    case RiveNativeInitFailed():
      break;
  }
  final database = AppDatabase.open();
  await configureDependencies(database: database);
  await getIt<SyncCoordinator>().start();
  Bloc.observer = AppBlocObserver();
  runApp(const TaragApp());
}

class TaragApp extends StatelessWidget {
  const TaragApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthBloc>()..add(const AuthRestoreRequested()),
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: TaragTheme.light(),
        darkTheme: TaragTheme.dark(),
        themeMode: ThemeMode.system,
        onGenerateRoute: AppRouter.onGenerateRoute,
        initialRoute: AppRouter.home,
      ),
    );
  }
}
