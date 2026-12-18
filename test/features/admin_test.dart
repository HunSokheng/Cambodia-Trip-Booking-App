import 'package:cambodia_trip_booking/core/providers/core_providers.dart';
import 'package:cambodia_trip_booking/features/admin/data/admin_providers.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Dio dio;
  late Map<String, Object> responses;
  late List<RequestOptions> requests;

  setUp(() {
    dio = Dio();
    responses = {};
    requests = [];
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

  test('current role provider reads the signed-in account role', () async {
    responses['/v1/me/role'] = 'owner';
    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);

    expect(await container.read(currentUserRoleProvider.future), 'owner');
    expect(requests.single.path, '/v1/me/role');
  });

  test('current role parser rejects an unknown role value', () {
    expect(() => parseCurrentUserRole('superuser'), throwsFormatException);
    expect(() => parseCurrentUserRole(null), throwsFormatException);
  });

  test('admin bookings provider maps production booking rows', () async {
    responses['/v1/admin/bookings'] = [
      {
        'id': 'booking-1',
        'contact_full_name': 'Sample Traveller',
        'payment_status': 'pending',
      },
    ];
    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);

    final rows = await container.read(adminBookingsProvider.future);
    expect(rows, hasLength(1));
    expect(rows.single['id'], 'booking-1');
    expect(rows.single['payment_status'], 'pending');
  });

  test('payment review calls the fixed admin endpoint and payload', () async {
    responses['/v1/admin/bookings/payment'] = {'id': 'booking-1'};
    await reviewAdminPayment(
      dio,
      bookingId: 'booking-1',
      approved: true,
    );

    expect(requests.single.path, '/v1/admin/bookings/payment');
    expect(requests.single.data, {
      'p_booking_id': 'booking-1',
      'p_approved': true,
      'p_note': '',
    });
  });

  test('admin catalog providers read protected destination and trip lists', () async {
    responses['/v1/admin/destinations'] = [
      {'id': 'angkor_wat', 'name': 'Angkor Wat'},
    ];
    responses['/v1/admin/trips'] = [
      {'id': 'angkor_sunrise', 'title': 'Angkor Sunrise'},
    ];
    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);

    final destinations = await container.read(adminDestinationsProvider.future);
    final trips = await container.read(adminTripsProvider.future);
    expect(destinations.single['id'], 'angkor_wat');
    expect(trips.single['id'], 'angkor_sunrise');
    expect(requests.map((request) => request.path), [
      '/v1/admin/destinations',
      '/v1/admin/trips',
    ]);
  });

  test('admin catalog mutations use the authenticated CRUD endpoints', () async {
    for (final path in [
      '/v1/admin/destinations',
      '/v1/admin/destinations/angkor_wat',
      '/v1/admin/destinations/koh_rong',
      '/v1/admin/trips',
      '/v1/admin/trips/angkor_sunrise',
    ]) {
      responses[path] = [
        {'id': path.split('/').last},
      ];
    }

    final destination = {
      'id': 'koh_rong',
      'name': 'Koh Rong',
      'province': 'Preah Sihanouk',
      'category': 'beaches',
    };
    await saveAdminDestination(dio, data: destination);
    await saveAdminDestination(
      dio,
      id: 'angkor_wat',
      data: {'name': 'Angkor Wat'},
    );
    await deleteAdminDestination(dio, 'koh_rong');

    final trip = {
      'id': 'angkor_sunrise',
      'destination_id': 'angkor_wat',
      'title': 'Angkor Sunrise',
      'price_per_person': 45,
      'duration_days': 1,
      'max_group_size': 10,
    };
    await saveAdminTrip(dio, data: trip);
    await saveAdminTrip(
      dio,
      id: 'angkor_sunrise',
      data: {'status': 'published'},
    );
    await deleteAdminTrip(dio, 'angkor_sunrise');

    expect(requests.map((request) => request.method), [
      'POST',
      'PATCH',
      'DELETE',
      'POST',
      'PATCH',
      'DELETE',
    ]);
    expect(requests.map((request) => request.path), [
      '/v1/admin/destinations',
      '/v1/admin/destinations/angkor_wat',
      '/v1/admin/destinations/koh_rong',
      '/v1/admin/trips',
      '/v1/admin/trips/angkor_sunrise',
      '/v1/admin/trips/angkor_sunrise',
    ]);
  });

}
