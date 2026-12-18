import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/config/app_config.dart';
import '../data/json_asset_source.dart';
import '../network/api_client.dart';
import '../network/live_api.dart';
import '../security/token_store.dart';
import '../storage/key_value_store.dart';

/// Dependency-injection roots. `main.dart` overrides the storage providers
/// with real implementations; tests override them with `InMemoryStore`.

final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);

/// Current time. Override in tests for deterministic dates.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Non-sensitive preferences (theme, language, favourites).
final preferencesStoreProvider = Provider<KeyValueStore>(
  (ref) => throw UnimplementedError('Override preferencesStoreProvider'),
);

/// Encrypted storage for personal data and credentials.
final secureStoreProvider = Provider<KeyValueStore>(
  (ref) => throw UnimplementedError('Override secureStoreProvider'),
);

final tokenStoreProvider = Provider<TokenStore>(
  (ref) => TokenStore(ref.watch(secureStoreProvider)),
);

final dioProvider = Provider<Dio>((ref) {
  final dio = createDio(
    ref.watch(appConfigProvider),
    ref.watch(tokenStoreProvider),
  );
  ref.onDispose(dio.close);
  return dio;
});

/// Bundled JSON sample data. Simulates network latency outside tests.
final jsonAssetSourceProvider = Provider<JsonAssetSource>((ref) {
  if (!ref.watch(appConfigProvider).useMockData) {
    final dio = ref.watch(dioProvider);
    return JsonAssetSource((path) => catalogueAsset(dio, path));
  }
  return JsonAssetSource(
    rootBundle.loadString,
    latency: const Duration(milliseconds: 450),
  );
});
