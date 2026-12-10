import 'dart:convert';
import 'dart:math';

import '../../../core/errors/app_exception.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/storage/key_value_store.dart';
import '../domain/entities/booking.dart';
import '../domain/repositories/booking_repository.dart';

/// Saves DEMO bookings in encrypted device storage. No operator is contacted
/// and no payment is processed; references are prefixed `DEMO-`.
///
/// A future `RemoteBookingRepository` would POST to the booking API and
/// return the server-issued reference; the domain contract stays the same.
class LocalBookingRepository implements BookingRepository {
  LocalBookingRepository(
    this._store, {
    DateTime Function()? clock,
    Random? random,
    this.latency = Duration.zero,
  }) : _clock = clock ?? DateTime.now,
       _random = random ?? Random.secure();

  static const storageKey = 'bookings.v1';

  final KeyValueStore _store;
  final DateTime Function() _clock;
  final Random _random;
  final Duration latency;

  Future<List<Booking>> _read() async {
    final raw = await _store.read(storageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      return [
        for (final item in jsonDecode(raw) as List<Object?>)
          Booking.fromJson((item! as Map).cast<String, Object?>()),
      ];
    } on Object catch (e) {
      // Corrupt data must not crash the app: log (without content) and reset.
      AppLogger.error('bookings.corrupt', error: e);
      return [];
    }
  }

  Future<void> _write(List<Booking> bookings) => _store.write(
    storageKey,
    jsonEncode([for (final b in bookings) b.toJson()]),
  );

  @override
  Future<List<Booking>> fetchAll() async =>
      (await _read())
        ..sort((a, b) => a.departureDate.compareTo(b.departureDate));

  @override
  Future<Booking> create(BookingRequest request) async {
    if (request.travellers < 1) {
      throw const ValidationException('At least one traveller is required');
    }
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final now = _clock();
    final booking = Booking(
      id: '${now.microsecondsSinceEpoch}-${_random.nextInt(1 << 20)}',
      reference: 'DEMO-${_code(6)}',
      request: request,
      createdAt: now,
    );
    await _write([...await _read(), booking]);
    AppLogger.info('booking.created', {'tripId': request.tripId});
    return booking;
  }

  @override
  Future<Booking> cancel(String bookingId) async {
    final all = await _read();
    final index = all.indexWhere((b) => b.id == bookingId);
    if (index == -1) throw NotFoundException('Booking $bookingId');
    final updated = all[index].copyWith(status: BookingStatus.cancelled);
    all[index] = updated;
    await _write(all);
    AppLogger.info('booking.cancelled', {'tripId': updated.tripId});
    return updated;
  }

  @override
  Future<void> clear() => _store.delete(storageKey);

  // Unambiguous characters only (no 0/O, 1/I).
  static const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  String _code(int length) => String.fromCharCodes(
    List.generate(
      length,
      (_) => _alphabet.codeUnitAt(_random.nextInt(_alphabet.length)),
    ),
  );
}
