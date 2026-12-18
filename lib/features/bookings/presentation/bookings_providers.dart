import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/live_api.dart';
import '../../../core/providers/core_providers.dart';
import '../../trips/domain/entities/trip.dart';
import '../data/booking_repository_impl.dart';
import '../domain/entities/booking.dart';
import '../domain/repositories/booking_repository.dart';
import '../domain/usecases/booking_usecases.dart';

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => !ref.watch(appConfigProvider).useMockData
      ? ApiBookings(ref.watch(dioProvider))
      : LocalBookingRepository(
          ref.watch(secureStoreProvider),
          clock: ref.watch(clockProvider),
          latency: const Duration(milliseconds: 600),
        ),
);

final createBookingProvider = Provider<CreateBooking>(
  (ref) => CreateBooking(
    ref.watch(bookingRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final cancelBookingProvider = Provider<CancelBooking>(
  (ref) => CancelBooking(
    ref.watch(bookingRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// All saved (demo) bookings.
final bookingsProvider = AsyncNotifierProvider<BookingsNotifier, List<Booking>>(
  BookingsNotifier.new,
);

class BookingsNotifier extends AsyncNotifier<List<Booking>> {
  @override
  Future<List<Booking>> build() =>
      ref.watch(bookingRepositoryProvider).fetchAll();

  /// Validates and saves. Throws `AppException` so the screen can show an
  /// inline error and keep the user's input.
  Future<Booking> create(Trip trip, BookingRequest request) async {
    final booking = await ref.read(createBookingProvider)(trip, request);
    await _reload();
    return booking;
  }

  Future<void> cancel(Booking booking) async {
    await ref.read(cancelBookingProvider)(booking);
    await _reload();
  }

  Future<void> clear() async {
    await ref.read(bookingRepositoryProvider).clear();
    state = const AsyncData([]);
  }

  Future<void> _reload() async =>
      state = AsyncData(await ref.read(bookingRepositoryProvider).fetchAll());
}

/// Bookings grouped for the My Bookings tabs.
final bookingGroupsProvider = Provider<AsyncValue<BookingGroups>>((ref) {
  final now = ref.watch(clockProvider)();
  return ref
      .watch(bookingsProvider)
      .whenData((b) => BookingGroups.from(b, now));
});

final bookingByIdProvider = Provider.family<Booking?, String>((ref, id) {
  for (final b in ref.watch(bookingsProvider).value ?? const <Booking>[]) {
    if (b.id == id) return b;
  }
  return null;
});

/// The booking being reviewed (step 2). Kept in state rather than passed
/// through the URL, so personal details never appear in routes or logs.
final bookingDraftProvider =
    NotifierProvider<BookingDraftNotifier, BookingRequest?>(
      BookingDraftNotifier.new,
    );

class BookingDraftNotifier extends Notifier<BookingRequest?> {
  @override
  BookingRequest? build() => null;

  void set(BookingRequest request) => state = request;
  void clear() => state = null;
}
