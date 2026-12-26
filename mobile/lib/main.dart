import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/bloc/app_bloc_observer.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/offline/sync_coordinator.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      onGenerateRoute: AppRouter.onGenerateRoute,
      initialRoute: AppRouter.home,
    );
  }
}
