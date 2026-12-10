import 'package:cambodia_trip_booking/core/errors/app_exception.dart';
import 'package:cambodia_trip_booking/core/storage/key_value_store.dart';
import 'package:cambodia_trip_booking/features/bookings/presentation/bookings_providers.dart';
import 'package:cambodia_trip_booking/features/explore/presentation/explore_providers.dart';
import 'package:cambodia_trip_booking/features/destinations/domain/entities/destination.dart';
import 'package:cambodia_trip_booking/features/favorites/data/favorites_repository.dart';
import 'package:cambodia_trip_booking/features/favorites/presentation/favorites_providers.dart';
import 'package:cambodia_trip_booking/features/profile/data/profile_repository.dart';
import 'package:cambodia_trip_booking/features/profile/domain/user_profile.dart';
import 'package:cambodia_trip_booking/features/profile/presentation/profile_providers.dart';
import 'package:cambodia_trip_booking/features/settings/data/settings_repository.dart';
import 'package:cambodia_trip_booking/features/settings/domain/app_settings.dart';
import 'package:cambodia_trip_booking/features/settings/presentation/settings_providers.dart';
import 'package:cambodia_trip_booking/shared/providers/catalog_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures.dart';
import '../helpers.dart';

void main() {
  late InMemoryStore prefs;
  late InMemoryStore secure;
  late ProviderContainer container;

  setUp(() {
    prefs = InMemoryStore();
    secure = InMemoryStore();
    container = ProviderContainer(
      overrides: testOverrides(prefs: prefs, secure: secure),
    );
    addTearDown(container.dispose);
  });

  group('Repositories', () {
    test('profile round-trips and is stored in secure storage only', () async {
      final repo = ProfileRepository(secure);
      const profile = UserProfile(fullName: 'Dara', email: 'd@example.com');
      await repo.save(profile);
      expect((await repo.load()).toJson(), profile.toJson());
      expect(secure.data.keys, [ProfileRepository.storageKey]);
      expect(prefs.data, isEmpty);
    });

    test('favourites and settings round-trip; bad data falls back', () async {
      final favs = FavoritesRepository(prefs);
      await favs.save({'kep', 'bayon'});
      expect(await favs.load(), {'kep', 'bayon'});
      await prefs.write(FavoritesRepository.storageKey, 'not json');
      expect(await favs.load(), isEmpty);

      final settings = SettingsRepository(prefs);
      const s = AppSettings(
        theme: AppThemePreference.dark,
        language: AppLanguage.khmer,
      );
      await settings.save(s);
      expect(await settings.load(), s);
      await prefs.write(SettingsRepository.themeKey, 'neon');
      expect((await settings.load()).theme, AppThemePreference.system);
    });
  });

  group('Providers', () {
    test('catalogProvider loads the sample data', () async {
      final catalog = await container.read(catalogProvider.future);
      expect(catalog.destinations, hasLength(10));
      expect(
        container.read(tripProvider('angkor_sunrise')).value?.pricePerPerson,
        45,
      );
    });

    test(
      'catalogProvider surfaces load failures as StorageException',
      () async {
        final failing = ProviderContainer(
          overrides: testOverrides(
            assetLoader: (_) async => throw Exception('offline'),
          ),
        );
        addTearDown(failing.dispose);
        failing.read(catalogProvider);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        final state = failing.read(catalogProvider);
        expect(state.hasError, isTrue);
        expect(state.error, isA<StorageException>());
      },
    );

    test('explore filter drives search results', () async {
      await container.read(catalogProvider.future);
      final filter = container.read(exploreFilterProvider.notifier);
      filter.setCategory(DestinationCategory.temples);
      expect(container.read(destinationResultsProvider).value, hasLength(3));
      filter.setText('bayon');
      expect(
        container.read(destinationResultsProvider).value?.single.id,
        'bayon',
      );
      filter.clearFilters();
      expect(container.read(destinationResultsProvider).value, hasLength(10));
    });

    test('favourites toggle and persist', () async {
      await container.read(favoritesProvider.future);
      final notifier = container.read(favoritesProvider.notifier);
      await notifier.toggle('kep');
      expect(container.read(isFavoriteProvider('kep')), isTrue);
      expect(await FavoritesRepository(prefs).load(), {'kep'});
      await notifier.toggle('kep');
      expect(container.read(isFavoriteProvider('kep')), isFalse);
    });

    test('settings persist to preferences', () async {
      await container
          .read(settingsProvider.notifier)
          .setTheme(AppThemePreference.dark);
      await container
          .read(settingsProvider.notifier)
          .setLanguage(AppLanguage.khmer);
      expect(
        await SettingsRepository(prefs).load(),
        const AppSettings(
          theme: AppThemePreference.dark,
          language: AppLanguage.khmer,
        ),
      );
    });

    test(
      'bookings: create, group, cancel; contact data stays encrypted',
      () async {
        await container.read(bookingsProvider.future);
        final trip = (await container.read(
          catalogProvider.future,
        )).trip('angkor_sunrise')!;
        final notifier = container.read(bookingsProvider.notifier);
        final booking = await notifier.create(trip, testRequest());

        expect(container.read(bookingGroupsProvider).value?.upcoming, [
          booking,
        ]);
        expect(prefs.data.values.join(), isNot(contains('dara@example.com')));
        expect(secure.data.values.join(), contains('dara@example.com'));

        await notifier.cancel(booking);
        final groups = container.read(bookingGroupsProvider).value!;
        expect(groups.upcoming, isEmpty);
        expect(groups.cancelled.single.id, booking.id);
      },
    );

    test('profile save and clear', () async {
      await container.read(profileProvider.future);
      const p = UserProfile(fullName: 'Sophea');
      await container.read(profileProvider.notifier).save(p);
      expect(container.read(profileProvider).value?.fullName, 'Sophea');
      await container.read(profileProvider.notifier).clear();
      expect(container.read(profileProvider).value?.fullName, isEmpty);
      expect(secure.data, isEmpty);
    });
  });
}
