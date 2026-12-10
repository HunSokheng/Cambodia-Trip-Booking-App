import 'dart:convert';

import '../../../core/storage/key_value_store.dart';
import '../domain/user_profile.dart';

/// Stores the traveller profile in encrypted storage (it contains personal
/// data: name, email, phone).
class ProfileRepository {
  ProfileRepository(this._secure);

  static const storageKey = 'profile.v1';

  final KeyValueStore _secure;

  Future<UserProfile> load() async {
    final raw = await _secure.read(storageKey);
    if (raw == null) return const UserProfile();
    try {
      return UserProfile.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
    } on Object {
      return const UserProfile();
    }
  }

  Future<void> save(UserProfile profile) =>
      _secure.write(storageKey, jsonEncode(profile.toJson()));

  Future<void> clear() => _secure.delete(storageKey);
}
