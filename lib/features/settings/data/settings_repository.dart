import '../../../core/storage/key_value_store.dart';
import '../domain/app_settings.dart';

/// Appearance and language preferences (not sensitive).
class SettingsRepository {
  SettingsRepository(this._prefs);

  static const themeKey = 'settings.themeMode';
  static const languageKey = 'settings.language';

  final KeyValueStore _prefs;

  Future<AppSettings> load() async => AppSettings(
    theme:
        AppThemePreference.values.asNameMap()[await _prefs.read(themeKey)] ??
        AppThemePreference.system,
    language:
        AppLanguage.values.asNameMap()[await _prefs.read(languageKey)] ??
        AppLanguage.system,
  );

  Future<void> save(AppSettings settings) async {
    await _prefs.write(themeKey, settings.theme.name);
    await _prefs.write(languageKey, settings.language.name);
  }

  Future<void> clear() async {
    await _prefs.delete(themeKey);
    await _prefs.delete(languageKey);
  }
}
