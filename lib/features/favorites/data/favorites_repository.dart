import 'dart:convert';

import '../../../core/storage/key_value_store.dart';

/// Saved destination ids (not sensitive, so plain preferences).
class FavoritesRepository {
  FavoritesRepository(this._prefs);

  static const storageKey = 'favourites.v1'; // gitleaks:allow local preference name

  final KeyValueStore _prefs;

  Future<Set<String>> load() async {
    final raw = await _prefs.read(storageKey);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as List<Object?>).whereType<String>().toSet();
    } on Object {
      return {};
    }
  }

  Future<void> save(Set<String> ids) =>
      _prefs.write(storageKey, jsonEncode(ids.toList()..sort()));

  Future<void> clear() => _prefs.delete(storageKey);
}
