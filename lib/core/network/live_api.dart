import 'dart:convert';
import 'package:dio/dio.dart';
import '../../features/bookings/domain/entities/booking.dart';
import '../../features/bookings/domain/repositories/booking_repository.dart';
import '../../features/profile/data/profile_repository.dart';
import '../../features/profile/domain/user_profile.dart';
import '../errors/app_exception.dart';
import 'api_client.dart';

typedef Json = Map<String, dynamic>;

Future<T> remote<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on DioException catch (e) {
    throw mapDioException(e);
  } on Object catch (e) {
    throw UnexpectedException.from(e);
  }
}

Future<String> catalogueAsset(Dio dio, String path) => remote(() async {
  final key = path.endsWith('trips.json') ? 'trips' : 'destinations';
  final rows = (await dio.get<List<dynamic>>('/v1/$key')).data!.cast<Json>();
  return jsonEncode({
    key: [
      for (final row in rows)
        if (key != 'trips' ||
            (row['currency'] == 'USD' &&
                row['price_per_person'] is num &&
                row['price_per_person'] ==
                    (row['price_per_person'] as num).truncate()))
          {
            for (final entry in row.entries)
              entry.key.replaceAllMapped(
                RegExp('_([a-z])'),
                (m) => m[1]!.toUpperCase(),
              ): entry.value,
            'image': (row['image_asset'] as String).split('/').last,
            'rating': 0,
            'host': {'name': row['host_name'], 'bio': row['host_bio']},
          },
    ],
  });
});

class ApiProfile implements ProfileRepository {
  ApiProfile(this.dio);
  final Dio dio;
  @override
  Future<UserProfile> load() => remote(() async {
    final rows = (await dio.get<List<dynamic>>(
      '/v1/profile',
    )).data!.cast<Json>();
    if (rows.isEmpty) return const UserProfile();
    final row = rows.single;
    return UserProfile(
      fullName: row['display_name'] as String,
      email: row['contact_email'] as String,
      phone: row['phone'] as String,
      homeCountry: row['home_country'] as String,
    );
  });
  @override
  Future<void> save(UserProfile profile) => remote(() async {
    await dio.post<void>(
      '/v1/profile',
      data: {
        'p_name': profile.fullName,
        'p_phone': profile.phone,
        'p_email': profile.email,
        'p_country': profile.homeCountry,
      },
    );
  });
  @override
  Future<void> clear() async {} // Device reset must never delete hosted data.
}

class ApiBookings implements BookingRepository {
  ApiBookings(this.dio);
  final Dio dio;
  static Booking decode(Json row) {
    final id = row['id'] as String;
    if (row['currency'] != 'USD' ||
        row['unit_price_snapshot'] !=
            (row['unit_price_snapshot'] as num).truncate() ||
        !['requested', 'cancelled'].contains(row['status'])) {
      throw const UnexpectedException('Unsupported booking');
    }
    return Booking.fromJson({
      'id': id,
      'reference': 'REQ-$id',
      'createdAt': row['created_at'],
      'status': row['status'],
      'tripId': row['trip_id'],
      'departureDate': row['departure_date'],
      'travellers': row['travellers'],
      'unitPrice': row['unit_price_snapshot'],
      'specialRequests': row['special_requests'],
      'contact': {
        'fullName': row['contact_full_name'],
        'email': row['contact_email'],
        'phone': row['contact_phone'],
      },
    });
  }

  @override
  Future<List<Booking>> fetchAll() => remote(
    () async => (await dio.get<List<dynamic>>(
      '/v1/bookings',
    )).data!.cast<Json>().map(decode).toList(),
  );
  Future<Booking> _post(String path, Json data) => remote(() async {
    final result = (await dio.post<Object>(path, data: data)).data;
    return decode((result is List ? result.single : result) as Json);
  });
  @override
  Future<Booking> create(BookingRequest request) => _post('/v1/bookings', {
    'p_trip': request.tripId,
    'p_date': request.departureDate.toIso8601String().split('T').first,
    'p_count': request.travellers,
    'p_price': request.unitPrice,
    'p_name': request.contact.fullName,
    'p_email': request.contact.email,
    'p_phone': request.contact.phone,
    'p_notes': request.specialRequests,
  });
  @override
  Future<Booking> cancel(String bookingId) =>
      _post('/v1/bookings/cancel', {'p_id': bookingId});
  @override
  Future<void> clear() async {}
}
