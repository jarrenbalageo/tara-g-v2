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
  });
}
