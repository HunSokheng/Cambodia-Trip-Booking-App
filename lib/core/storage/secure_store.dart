import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../errors/app_exception.dart';
import 'key_value_store.dart';

/// Encrypted storage: iOS Keychain / Android Keystore-backed encryption.
/// Used for personal data (profile, booking contact details) and tokens.
class SecureStore implements KeyValueStore {
  SecureStore([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _guard(() => _storage.read(key: key));

  @override
  Future<void> write(String key, String value) =>
      _guard(() => _storage.write(key: key, value: value));

  @override
  Future<void> delete(String key) => _guard(() => _storage.delete(key: key));

  Future<T> _guard<T>(Future<T> Function() op) async {
    try {
      return await op();
    } on Object catch (e) {
      throw StorageException('Secure storage operation failed', e);
    }
  }
}
