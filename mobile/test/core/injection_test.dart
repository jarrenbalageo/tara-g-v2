import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:tarag/core/di/injection.dart';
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
import 'package:tarag/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:tarag/features/onboarding/domain/usecases/load_onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/usecases/save_onboarding_draft.dart';
import 'package:tarag/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:tarag/features/onboarding/presentation/cubit/onboarding_cubit.dart';

final getIt = GetIt.instance;

void main() {
  tearDown(() async {
    if (getIt.isRegistered<AppDatabase>()) {
      await getIt<AppDatabase>().close();
    }
    await getIt.reset();
  });

  test('registers core services', () async {
    await configureDependencies(database: AppDatabase.memory());
    expect(getIt<ApiClient>(), isA<ApiClient>());
    expect(getIt<AppDatabase>(), isA<AppDatabase>());
    expect(getIt<SecureTokenStore>(), isA<SecureTokenStore>());
    expect(getIt<ConnectivityMonitor>(), isA<ConnectivityMonitor>());
    expect(getIt<CacheThenNetwork>(), isA<CacheThenNetwork>());
    expect(getIt<OutboxStore>(), isA<OutboxStore>());
    expect(getIt<OutboxProcessor>(), isA<OutboxProcessor>());
    expect(getIt<GpsQueue>(), isA<GpsQueue>());
    expect(getIt<SyncCoordinator>(), isA<SyncCoordinator>());
    expect(getIt<OnboardingLocalDataSource>(), isA<OnboardingLocalDataSource>());
    expect(getIt<OnboardingRepository>(), isA<OnboardingRepository>());
    expect(getIt<LoadOnboardingDraft>(), isA<LoadOnboardingDraft>());
    expect(getIt<SaveOnboardingDraft>(), isA<SaveOnboardingDraft>());
    expect(getIt<OnboardingCubit>(), isA<OnboardingCubit>());
    expect(getIt<AuthBloc>(), isA<AuthBloc>());
    expect(identical(getIt<AuthBloc>(), getIt<AuthBloc>()), isTrue);
  });
}
