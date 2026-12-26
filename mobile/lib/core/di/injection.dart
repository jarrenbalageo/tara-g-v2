import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/api_client.dart';
import 'package:tarag/core/network/connectivity_monitor.dart';
import 'package:tarag/core/offline/cache_then_network.dart';
import 'package:tarag/core/offline/gps_queue.dart';
import 'package:tarag/core/offline/outbox_processor.dart';
import 'package:tarag/core/offline/outbox_store.dart';
import 'package:tarag/core/offline/sync_coordinator.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/core/storage/secure_token_store.dart';
import 'package:tarag/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:tarag/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:tarag/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:tarag/features/onboarding/domain/usecases/load_onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/usecases/save_onboarding_draft.dart';
import 'package:tarag/features/onboarding/presentation/cubit/onboarding_cubit.dart';

final getIt = GetIt.instance;

String localApiBaseUrl() {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8000';
  }
  return 'http://127.0.0.1:8000';
}

Future<void> configureDependencies({
  AppDatabase? database,
  String? baseUrl,
}) async {
  if (getIt.isRegistered<AppDatabase>() ||
      getIt.isRegistered<ApiClient>() ||
      getIt.isRegistered<SecureTokenStore>()) {
    await getIt.reset();
  }

  getIt.registerLazySingleton<AppDatabase>(
    () => database ?? AppDatabase.open(),
  );
  getIt.registerLazySingleton<SecureTokenStore>(SecureTokenStore.new);
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(
      baseUrl: baseUrl ?? localApiBaseUrl(),
      readToken: getIt<SecureTokenStore>().read,
    ),
  );
  getIt.registerLazySingleton<ConnectivityMonitor>(ConnectivityPlusMonitor.new);
  getIt.registerLazySingleton(() => CacheThenNetwork(getIt<AppDatabase>()));
  getIt.registerLazySingleton(() => OutboxStore(getIt<AppDatabase>()));
  getIt.registerLazySingleton(() => GpsQueue(getIt<AppDatabase>()));
  getIt.registerLazySingleton(
    () => OutboxProcessor(
      store: getIt<OutboxStore>(),
      send: (_) async {
        // Write endpoints land with later slices; keep mutations unsynced.
        throw const Failure(
          code: 'server_error',
          message: 'No outbox handler registered',
        );
      },
    ),
  );
  getIt.registerLazySingleton(
    () => SyncCoordinator(
      connectivity: getIt<ConnectivityMonitor>(),
      outbox: getIt<OutboxProcessor>(),
      gpsQueue: getIt<GpsQueue>(),
    ),
  );
  getIt.registerLazySingleton(
    () => OnboardingLocalDataSource(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<OnboardingRepository>(
    () => OnboardingRepositoryImpl(getIt<OnboardingLocalDataSource>()),
  );
  getIt.registerLazySingleton(
    () => LoadOnboardingDraft(getIt<OnboardingRepository>()),
  );
  getIt.registerLazySingleton(
    () => SaveOnboardingDraft(getIt<OnboardingRepository>()),
  );
  getIt.registerFactory(
    () => OnboardingCubit(
      loadDraft: getIt<LoadOnboardingDraft>(),
      saveDraft: getIt<SaveOnboardingDraft>(),
    ),
  );
}
