import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/live_api.dart';
import '../../../core/providers/core_providers.dart';

final currentUserRoleProvider = FutureProvider<String>((ref) async {
  final response = await ref.watch(dioProvider).get<String>('/v1/me/role');
  final role = response.data?.trim();
  if (role == null || !const {'owner', 'admin', 'traveller'}.contains(role)) {
    throw const FormatException('The server returned an invalid account role.');
  }
  return role;
});

final adminBookingsProvider =
    FutureProvider.autoDispose<List<Json>>((ref) async {
      final response = await ref
          .watch(dioProvider)
          .get<List<dynamic>>('/v1/admin/bookings');
      return (response.data ?? const [])
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList(growable: false);
    });

Future<void> reviewAdminPayment(
  WidgetRef ref, {
  required String bookingId,
  required bool approved,
}) async {
  await ref.read(dioProvider).post<void>(
    '/v1/admin/bookings/payment',
    data: {
      'p_booking_id': bookingId,
      'p_approved': approved,
      'p_note': '',
    },
  );
  ref.invalidate(adminBookingsProvider);
}
