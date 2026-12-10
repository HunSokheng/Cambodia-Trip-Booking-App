import '../storage/key_value_store.dart';

/// Holds authentication tokens. Backed by the platform's encrypted storage
/// (Keychain / Android Keystore) via [SecureKeyValueStore]. Prepared for
/// the future authentication feature; nothing writes tokens yet.
class TokenStore {
  TokenStore(this._store);

  static const _accessKey = 'auth.accessToken';
  static const _refreshKey = 'auth.refreshToken';

  final KeyValueStore _store;

  Future<String?> readAccessToken() => _store.read(_accessKey);
  Future<String?> readRefreshToken() => _store.read(_refreshKey);

  Future<void> save({required String accessToken, String? refreshToken}) async {
    await _store.write(_accessKey, accessToken);
    if (refreshToken != null) await _store.write(_refreshKey, refreshToken);
  }

  Future<void> clear() async {
    await _store.delete(_accessKey);
    await _store.delete(_refreshKey);
  }
}
