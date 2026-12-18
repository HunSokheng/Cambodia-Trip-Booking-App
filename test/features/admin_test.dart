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

  test('current role provider rejects an unknown role value', () async {
    responses['/v1/me/role'] = 'superuser';
    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(currentUserRoleProvider, (_, _) {});
    addTearDown(subscription.close);

    await expectLater(
      container.read(currentUserRoleProvider.future),
      throwsA(isA<FormatException>()),
    );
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
}
