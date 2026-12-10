/// Key-value storage abstraction so repositories do not depend on a specific
/// plugin. Implementations:
/// - `SharedPrefsStore`: non-sensitive preferences (theme, language, favourites).
/// - `SecureStore`: encrypted storage for personal data and tokens.
/// - `InMemoryStore`: tests and previews.
abstract interface class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// In-memory store for tests and previews.
class InMemoryStore implements KeyValueStore {
  InMemoryStore([Map<String, String>? initial]) : _data = {...?initial};

  final Map<String, String> _data;

  /// Read-only view, for test assertions.
  Map<String, String> get data => Map.unmodifiable(_data);

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;

  @override
  Future<void> delete(String key) async => _data.remove(key);
}
