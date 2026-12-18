import 'package:cambodia_trip_booking/app/session.dart';
import 'package:cambodia_trip_booking/core/errors/app_exception.dart';
import 'package:cambodia_trip_booking/core/network/live_api.dart';
import 'package:cambodia_trip_booking/core/providers/core_providers.dart';
import 'package:cambodia_trip_booking/core/storage/key_value_store.dart';
import 'package:cambodia_trip_booking/features/bookings/domain/entities/booking.dart';
import 'package:cambodia_trip_booking/features/trips/data/trip_repository_impl.dart';
import 'package:cambodia_trip_booking/core/data/json_asset_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Dio dio;
  late Map<String, Object> responses;
  late List<RequestOptions> requests;
  setUp(() {
    dio = Dio();
    requests = [];
    responses = {};
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final data = responses[options.path];
          if (data == null) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
              ),
            );
          } else {
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                data: data,
                statusCode: 200,
              ),
            );
          }
        },
      ),
    );
  });
  test('login saves access token and offline sign-out clears it', () async {
    final store = InMemoryStore();
    final container = ProviderContainer(
      overrides: [
        secureStoreProvider.overrideWithValue(store),
        dioProvider.overrideWithValue(dio),
      ],
    );
    addTearDown(container.dispose);
    responses['/v1/login'] = {'access_token': 'fixture'};
    final session = container.read(signedInProvider.notifier);
    await session.login('test@example.org', 'fixture');
    expect(container.read(signedInProvider).value, isTrue);
    expect(
      await container.read(tokenStoreProvider).readAccessToken(),
      'fixture',
    );
    await session.logout();
    expect(store.data, isEmpty);
    expect(container.read(signedInProvider).value, isFalse);
  });
  test(
    'trip catalogue maps schedule and host without truncating prices',
    () async {
      final row = {
        'id': 't',
        'destination_id': 'd',
        'title': 'Trip',
        'image_asset': 'a.jpg',
        'host_name': 'Name',
        'departure_weekdays': [1],
        'max_group_size': 4,
        'currency': 'USD',
        'price_per_person': 10,
      };
      responses['/v1/trips'] = [
        row,
        {...row, 'price_per_person': 2.5},
      ];
      final trip = (await TripRepositoryImpl(
        JsonAssetSource((path) => catalogueAsset(dio, path)),
      ).fetchAll()).single;
      expect(trip.hostName, 'Name');
      expect(trip.departureWeekdays, {1});
    },
  );
  test('request status and cancellation use server values', () async {
    final row = {
      'id': 'b',
      'trip_id': 't',
      'departure_date': '2030-01-01',
      'created_at': '2026-01-01',
      'unit_price_snapshot': 10,
      'travellers': 2,
      'currency': 'USD',
      'status': 'requested',
    };
    responses['/v1/bookings'] = row;
    final repo = ApiBookings(dio);
    final booking = await repo.create(ApiBookings.decode(row).request);
    expect(booking.status, BookingStatus.requested);
    expect((requests.single.data as Map)['p_date'], '2030-01-01');
    responses['/v1/bookings/cancel'] = {...row, 'status': 'cancelled'};
    expect((await repo.cancel('b')).status, BookingStatus.cancelled);
  });
  test('profile handles network failure and maps contact details', () async {
    final repo = ApiProfile(dio);
    await expectLater(repo.load(), throwsA(isA<NetworkException>()));
    responses['/v1/profile'] = [
      {
        'display_name': 'Test',
        'contact_email': 'test@example.org',
        'phone': '12345678',
        'home_country': 'KH',
      },
    ];
    final profile = await repo.load();
    expect(profile.homeCountry, 'KH');
    await repo.save(profile);
    expect((requests.last.data as Map)['p_country'], 'KH');
  });
}
