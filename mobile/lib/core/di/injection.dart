import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:tarag/core/network/api_client.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/core/storage/secure_token_store.dart';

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
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(baseUrl: baseUrl ?? localApiBaseUrl()),
  );
  getIt.registerLazySingleton<SecureTokenStore>(SecureTokenStore.new);
}
