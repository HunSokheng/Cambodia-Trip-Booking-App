import 'package:cambodia_trip_booking/core/errors/app_exception.dart';
import 'package:cambodia_trip_booking/core/storage/key_value_store.dart';
import 'package:cambodia_trip_booking/features/bookings/data/booking_repository_impl.dart';
import 'package:cambodia_trip_booking/features/bookings/domain/entities/booking.dart';
import 'package:cambodia_trip_booking/features/bookings/domain/usecases/booking_usecases.dart';
import 'package:cambodia_trip_booking/features/destinations/domain/entities/destination.dart';
import 'package:cambodia_trip_booking/features/explore/domain/search_catalog.dart';
import 'package:cambodia_trip_booking/features/profile/domain/user_profile.dart';
import 'package:cambodia_trip_booking/shared/models/catalog.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures.dart';
import '../helpers.dart';

void main() {
  late Catalog catalog;

  setUpAll(() async => catalog = await loadTestCatalog());

  group('Sample catalogue (assets/mock_data)', () {
    test('loads 10 destinations and 12 trips through the mappers', () {
      expect(catalog.destinations, hasLength(10));
      expect(catalog.trips, hasLength(12));
    });

    test('every trip references an existing destination', () {
      for (final t in catalog.trips) {
        expect(catalog.destination(t.destinationId), isNotNull, reason: t.id);
      }
    });

    test('ids are unique and every destination has a trip', () {
      expect(catalog.trips.map((t) => t.id).toSet(), hasLength(12));
      expect(catalog.destinations.map((d) => d.id).toSet(), hasLength(10));
      for (final d in catalog.destinations) {
        expect(catalog.tripsFor(d.id), isNotEmpty, reason: d.id);
      }
    });

    test('trips have valid weekdays, prices and group sizes', () {
      for (final t in catalog.trips) {
        expect(t.departureWeekdays, isNotEmpty, reason: t.id);
        expect(t.departureWeekdays.every((d) => d >= 1 && d <= 7), isTrue);
        expect(t.pricePerPerson, greaterThan(0));
        expect(t.maxGroupSize, greaterThan(0));
        expect(t.imageAsset, startsWith('assets/images/destinations/'));
      }
    });

    test('derived lists', () {
      expect(catalog.featured.map((d) => d.id), contains('angkor_wat'));
      expect(catalog.recommended.first.rating, 4.9);
      expect(catalog.fromPrice('angkor_wat'), 45);
      expect(catalog.trip('unknown'), isNull);
    });
  });

  group('Trip.upcomingDepartures', () {
    test('only returns configured weekdays, strictly after "from"', () {
      final weekly = catalog.trip('angkor_3day')!; // Mon / Wed / Fri
      final dates = weekly.upcomingDepartures(DateTime(2026, 12, 7), count: 3);
      expect(dates, [
        DateTime(2026, 12, 9),
        DateTime(2026, 12, 11),
        DateTime(2026, 12, 14),
      ]);
    });

    test('crosses month and year boundaries', () {
      final weekly = catalog.trip('angkor_3day')!;
      final dates = weekly.upcomingDepartures(DateTime(2026, 12, 30), count: 2);
      expect(dates, [DateTime(2027, 1, 1), DateTime(2027, 1, 4)]);
    });
  });

  group('Entities', () {
    test('PriceBreakdown applies the sample service fee and rounds', () {
      const p = PriceBreakdown(45, 2);
      expect((p.subtotal, p.serviceFee, p.total), (90, 5, 95));
    });

    test('Booking JSON round-trip and classification', () {
      final booking = Booking(
        id: '1',
        reference: 'DEMO-ABC123',
        request: testRequest(
          travellers: 2,
        ).copyWith(paymentMethod: DemoPaymentMethod.abaPay),
        createdAt: DateTime(2026, 12, 10, 9),
      );
      expect(Booking.fromJson(booking.toJson()).toJson(), booking.toJson());
      final legacyJson = booking.toJson()..remove('paymentMethod');
      expect(Booking.fromJson(legacyJson).request.paymentMethod, isNull);
      expect(booking.isUpcoming(DateTime(2026, 12, 20, 23)), isTrue);
      expect(booking.isPast(DateTime(2026, 12, 21)), isTrue);
      final cancelled = booking.copyWith(status: BookingStatus.cancelled);
      expect(cancelled.isUpcoming(DateTime(2026, 12, 1)), isFalse);
      expect(cancelled.isPast(DateTime(2027, 1, 1)), isFalse);
    });

    test('UserProfile initials and JSON', () {
      expect(const UserProfile().initials, '?');
      expect(const UserProfile(fullName: 'sok dara').initials, 'SD');
      const p = UserProfile(fullName: 'Bopha', email: 'b@example.com');
      expect(UserProfile.fromJson(p.toJson()).toJson(), p.toJson());
      expect(p.isComplete, isFalse);
    });
  });

  group('SearchCatalog', () {
    const search = SearchCatalog();

    test('filters destinations by text and category', () {
      List<String> ids(SearchQuery q) => search
          .destinations(catalog.destinations, q)
          .map((d) => d.id)
          .toList();
      expect(ids(const SearchQuery()), hasLength(10));
      expect(ids(const SearchQuery(text: 'KAMPOT')), contains('kampot'));
      expect(
        ids(const SearchQuery(category: DestinationCategory.beaches)),
        unorderedEquals(['koh_rong', 'kep']),
      );
      expect(ids(const SearchQuery(text: 'zzz')), isEmpty);
    });

    test('trips match on their destination too', () {
      final trips = search.trips(
        catalog.trips,
        catalog.destinationsById,
        const SearchQuery(text: 'phnom penh'),
      );
      expect(trips.map((t) => t.id), containsAll(['pp_heritage', 'pp_food']));
      expect(trips.map((t) => t.id), isNot(contains('angkor_sunrise')));
    });
  });

  group('LocalBookingRepository', () {
    late InMemoryStore store;
    late LocalBookingRepository repo;

    setUp(() {
      store = InMemoryStore();
      repo = LocalBookingRepository(store, clock: () => testNow);
    });

    test('creates a DEMO-referenced booking and persists it', () async {
      final booking = await repo.create(testRequest());
      expect(booking.reference, matches(RegExp(r'^DEMO-[A-Z2-9]{6}$')));
      expect(booking.createdAt, testNow);
      expect(await LocalBookingRepository(store).fetchAll(), hasLength(1));
    });

    test('fetchAll sorts by departure date', () async {
      await repo.create(testRequest(date: DateTime(2027, 1, 5)));
      await repo.create(testRequest(date: DateTime(2026, 12, 20)));
      final dates = (await repo.fetchAll()).map((b) => b.departureDate);
      expect(dates, [DateTime(2026, 12, 20), DateTime(2027, 1, 5)]);
    });

    test('cancel marks a booking cancelled; unknown id throws', () async {
      final b = await repo.create(testRequest());
      expect((await repo.cancel(b.id)).status, BookingStatus.cancelled);
      expect(repo.cancel('nope'), throwsA(isA<NotFoundException>()));
    });

    test('corrupt stored data is ignored instead of crashing', () async {
      await store.write(LocalBookingRepository.storageKey, '{oops');
      expect(await repo.fetchAll(), isEmpty);
    });

    test('clear removes all bookings', () async {
      await repo.create(testRequest());
      await repo.clear();
      expect(await repo.fetchAll(), isEmpty);
    });
  });

  group('CreateBooking', () {
    late CreateBooking create;

    setUp(() {
      create = CreateBooking(
        LocalBookingRepository(InMemoryStore(), clock: () => testNow),
        clock: () => testNow,
      );
    });

    test('saves a valid request', () async {
      final booking = await create(
        catalog.trip('angkor_sunrise')!,
        testRequest(),
      );
      expect(booking.reference, startsWith('DEMO-'));
    });

    test('rejects invalid requests with ValidationException', () {
      final daily = catalog.trip('angkor_sunrise')!;
      final weekly = catalog.trip('angkor_3day')!; // Mon / Wed / Fri, US$289
      final invalid = <String, Future<Booking> Function()>{
        'zero travellers': () => create(daily, testRequest(travellers: 0)),
        'over capacity': () => create(daily, testRequest(travellers: 11)),
        'past date': () =>
            create(daily, testRequest(date: DateTime(2026, 12, 1))),
        'today': () => create(daily, testRequest(date: DateTime(2026, 12, 10))),
        'wrong weekday': () => create(
          weekly,
          testRequest(
            tripId: 'angkor_3day',
            unitPrice: 289,
            date: DateTime(2026, 12, 15), // Tuesday
          ),
        ),
        'stale price': () => create(daily, testRequest(unitPrice: 40)),
        'mismatched trip': () => create(weekly, testRequest()),
        'bad email': () => create(
          daily,
          testRequest(
            contact: const TravellerContact(
              fullName: 'Dara',
              email: 'nope',
              phone: '+85512345678',
            ),
          ),
        ),
      };
      for (final MapEntry(:key, :value) in invalid.entries) {
        expect(value(), throwsA(isA<ValidationException>()), reason: key);
      }
    });
  });

  group('CancelBooking and BookingGroups', () {
    test('only upcoming bookings can be cancelled', () async {
      final repo = LocalBookingRepository(
        InMemoryStore(),
        clock: () => testNow,
      );
      final cancel = CancelBooking(repo, clock: () => testNow);
      final upcoming = await repo.create(testRequest());
      final past = await repo.create(testRequest(date: DateTime(2026, 11, 1)));
      expect((await cancel(upcoming)).status, BookingStatus.cancelled);
      expect(cancel(past), throwsA(isA<ValidationException>()));
    });

    test('groups and orders bookings for the tabs', () {
      Booking b(String id, DateTime date, [BookingStatus? status]) => Booking(
        id: id,
        reference: 'DEMO-$id',
        request: testRequest(date: date),
        createdAt: testNow,
        status: status ?? BookingStatus.confirmed,
      );
      final groups = BookingGroups.from([
        b('far', DateTime(2027, 2, 1)),
        b('soon', DateTime(2026, 12, 12)),
        b('old', DateTime(2026, 10, 1)),
        b('recent', DateTime(2026, 12, 1)),
        b('gone', DateTime(2026, 12, 20), BookingStatus.cancelled),
      ], testNow);
      expect(groups.upcoming.map((b) => b.id), ['soon', 'far']);
      expect(groups.past.map((b) => b.id), ['recent', 'old']);
      expect(groups.cancelled.map((b) => b.id), ['gone']);
    });
  });
}
