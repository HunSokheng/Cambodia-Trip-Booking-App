import 'package:shared_preferences/shared_preferences.dart';

import '../errors/app_exception.dart';
import 'key_value_store.dart';

/// Device storage backed by `shared_preferences`.
///
/// Not encrypted: only for non-sensitive data (theme, language, saved
/// destination ids). Personal data and tokens go in `SecureStore`.
class SharedPrefsStore implements KeyValueStore {
  SharedPrefsStore(this._prefs);

  final SharedPreferencesAsync _prefs;

  static Future<SharedPrefsStore> create() async =>
      SharedPrefsStore(SharedPreferencesAsync());

  @override
  Future<String?> read(String key) => _guard(() => _prefs.getString(key));

  @override
  Future<void> write(String key, String value) =>
      _guard(() => _prefs.setString(key, value));

  @override
  Future<void> delete(String key) => _guard(() => _prefs.remove(key));

  Future<T> _guard<T>(Future<T> Function() op) async {
    try {
      return await op();
    } on Object catch (e) {
      throw StorageException('Preferences operation failed', e);
    }
  }
}
