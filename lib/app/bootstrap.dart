import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/logging/app_logger.dart';
import '../core/providers/core_providers.dart';
import '../core/storage/key_value_store.dart';
import '../core/storage/secure_store.dart';
import '../core/storage/shared_prefs_store.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/settings/presentation/settings_providers.dart';
import 'app.dart';
import 'config/app_config.dart';

/// Validates configuration, opens storage, loads settings and starts the
/// app. Errors are logged without personal data.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    AppLogger.error(
      'flutter.error',
      error: details.exception,
      stackTrace: details.stack,
    );
    if (kDebugMode) FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('platform.error', error: error, stackTrace: stack);
    return true;
  };

  LicenseRegistry.addLicense(() async* {
    final ofl = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Noto Sans Khmer'], ofl);
  });

  final config = AppConfig.fromEnvironment(); // validates
  final KeyValueStore prefs = await SharedPrefsStore.create();
  final KeyValueStore secure = SecureStore();
  final settings = await SettingsRepository(prefs).load();

  AppLogger.info('app.start', {'env': config.environment.name});

  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        preferencesStoreProvider.overrideWithValue(prefs),
        secureStoreProvider.overrideWithValue(secure),
        initialSettingsProvider.overrideWithValue(settings),
      ],
      child: const CambodiaTripApp(),
    ),
  );
}
