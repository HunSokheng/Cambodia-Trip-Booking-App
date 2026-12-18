import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/live_api.dart';
import '../../../core/providers/core_providers.dart';

String parseCurrentUserRole(String? value) {
  final role = value?.trim();
  if (role == null || !const {'owner', 'admin', 'traveller'}.contains(role)) {
    throw const FormatException('The server returned an invalid account role.');
  }
  return role;
}

final currentUserRoleProvider = FutureProvider<String>((ref) async {
  final response = await ref.watch(dioProvider).get<String>('/v1/me/role');
  return parseCurrentUserRole(response.data);
});

final adminBookingsProvider =
    FutureProvider.autoDispose<List<Json>>((ref) async {
      final response = await ref
          .watch(dioProvider)
          .get<List<dynamic>>('/v1/admin/bookings');
      return (response.data ?? const [])
          .map((row) => Map<String, dynamic>.from(row as Map<String, dynamic>))
          .toList(growable: false);
    });

Future<void> reviewAdminPayment(
  Dio dio, {
  required String bookingId,
  required bool approved,
}) async {
  await dio.post<void>(
    '/v1/admin/bookings/payment',
    data: {
      'p_booking_id': bookingId,
      'p_approved': approved,
      'p_note': '',
    },
  );
}

final adminDestinationsProvider =
    FutureProvider.autoDispose<List<Json>>((ref) async {
      final response = await ref
          .watch(dioProvider)
          .get<List<dynamic>>('/v1/admin/destinations');
      return (response.data ?? const [])
          .map((row) => Map<String, dynamic>.from(row as Map<String, dynamic>))
          .toList(growable: false);
    });

final adminTripsProvider =
    FutureProvider.autoDispose<List<Json>>((ref) async {
      final response = await ref
          .watch(dioProvider)
          .get<List<dynamic>>('/v1/admin/trips');
      return (response.data ?? const [])
          .map((row) => Map<String, dynamic>.from(row as Map<String, dynamic>))
          .toList(growable: false);
    });

Future<void> saveAdminDestination(
  Dio dio, {
  String? id,
  required Json data,
}) async {
  if (id == null) {
    await dio.post<List<dynamic>>('/v1/admin/destinations', data: data);
  } else {
    await dio.patch<List<dynamic>>('/v1/admin/destinations/$id', data: data);
  }
}

Future<void> deleteAdminDestination(Dio dio, String id) async {
  await dio.delete<List<dynamic>>('/v1/admin/destinations/$id');
}

Future<void> saveAdminTrip(
  Dio dio, {
  String? id,
  required Json data,
}) async {
  if (id == null) {
    await dio.post<List<dynamic>>('/v1/admin/trips', data: data);
  } else {
    await dio.patch<List<dynamic>>('/v1/admin/trips/$id', data: data);
  }
}

Future<void> deleteAdminTrip(Dio dio, String id) async {
  await dio.delete<List<dynamic>>('/v1/admin/trips/$id');
}
