import 'dart:io';

import 'package:cambodia_trip_booking/app/app.dart';
import 'package:cambodia_trip_booking/app/localization/l10n.dart';
import 'package:cambodia_trip_booking/core/data/json_asset_source.dart';
import 'package:cambodia_trip_booking/core/providers/core_providers.dart';
import 'package:cambodia_trip_booking/core/storage/key_value_store.dart';
import 'package:cambodia_trip_booking/features/settings/domain/app_settings.dart';
import 'package:cambodia_trip_booking/features/settings/presentation/settings_providers.dart';
import 'package:cambodia_trip_booking/shared/models/catalog.dart';
import 'package:cambodia_trip_booking/features/destinations/data/destination_repository_impl.dart';
import 'package:cambodia_trip_booking/features/trips/data/trip_repository_impl.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/misc.dart';

/// Fixed "now" for deterministic dates: Thursday 10 December 2026, 09:00.
final testNow = DateTime(2026, 12, 10, 9);

/// Reads bundled JSON from Flutter's asset bundle on web and from disk on VM.
/// Chrome tests cannot use dart:io to load project files.
Future<String> fileAssetLoader(String path) {
  if (kIsWeb) {
    TestWidgetsFlutterBinding.ensureInitialized();
    return rootBundle.loadString(path);
  }
  return File(path).readAsString();
}

JsonAssetSource testAssetSource({AssetLoader? loader}) =>
    JsonAssetSource(loader ?? fileAssetLoader);

/// The real sample catalogue, loaded through the production mappers.
Future<Catalog> loadTestCatalog() async {
  final source = testAssetSource();
  return Catalog(
    destinations: await DestinationRepositoryImpl(source).fetchAll(),
    trips: await TripRepositoryImpl(source).fetchAll(),
  );
}

/// English strings, for matching UI text in tests.
final en = lookupAppLocalizations(const Locale('en'));

/// Provider overrides with in-memory storage, a fixed clock, no artificial
/// latency and platform-aware bundled assets.
List<Override> testOverrides({
  KeyValueStore? prefs,
  KeyValueStore? secure,
  AssetLoader? assetLoader,
  AppSettings settings = const AppSettings(language: AppLanguage.english),
}) => [
  preferencesStoreProvider.overrideWithValue(prefs ?? InMemoryStore()),
  secureStoreProvider.overrideWithValue(secure ?? InMemoryStore()),
  clockProvider.overrideWithValue(() => testNow),
  jsonAssetSourceProvider.overrideWithValue(
    testAssetSource(loader: assetLoader),
  ),
  initialSettingsProvider.overrideWithValue(settings),
];

/// Pumps the whole app and returns its container for state assertions.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  List<Override>? overrides,
}) async {
  useTallPhoneSurface(tester);
  final container = ProviderContainer(overrides: overrides ?? testOverrides());
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const CambodiaTripApp(),
    ),
  );
  await settle(tester);
  return container;
}

/// Pumps after allowing asynchronous asset loading to complete.
Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

/// Use a tall phone-sized surface so long forms are laid out in full.
void useTallPhoneSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 4200);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}
