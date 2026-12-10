import 'package:meta/meta.dart';

/// Theme choice, independent of Flutter's `ThemeMode` so the domain layer
/// stays pure Dart.
enum AppThemePreference { system, light, dark }

/// UI language. `system` follows the device when it is English or Khmer.
enum AppLanguage {
  system(null),
  english('en'),
  khmer('km');

  const AppLanguage(this.languageCode);

  final String? languageCode;
}

@immutable
class AppSettings {
  const AppSettings({
    this.theme = AppThemePreference.system,
    this.language = AppLanguage.system,
  });

  final AppThemePreference theme;
  final AppLanguage language;

  AppSettings copyWith({AppThemePreference? theme, AppLanguage? language}) =>
      AppSettings(
        theme: theme ?? this.theme,
        language: language ?? this.language,
      );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.theme == theme &&
      other.language == language;

  @override
  int get hashCode => Object.hash(theme, language);
}
