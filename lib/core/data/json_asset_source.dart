import 'dart:convert';

import '../errors/app_exception.dart';

/// Reads a text asset. Production uses `rootBundle.loadString`; tests read
/// files directly, so data sources stay free of Flutter imports.
typedef AssetLoader = Future<String> Function(String path);

/// Loads bundled JSON (the mock "API responses" in `assets/mock_data/`).
///
/// [latency] simulates a network round trip so loading states are visible
/// during development. Tests pass [Duration.zero].
class JsonAssetSource {
  JsonAssetSource(this._load, {this.latency = Duration.zero});

  final AssetLoader _load;
  final Duration latency;

  /// Returns the list stored under [key] in the JSON object at [path].
  Future<List<Map<String, Object?>>> list(String path, String key) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    try {
      final json = jsonDecode(await _load(path)) as Map<String, Object?>;
      return (json[key]! as List<Object?>)
          .map((e) => (e! as Map).cast<String, Object?>())
          .toList();
    } on AppException {
      rethrow;
    } on Object catch (e) {
      throw StorageException('Could not read $path', e);
    }
  }
}
