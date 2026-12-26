import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/network/api_client.dart';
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
  });
}
