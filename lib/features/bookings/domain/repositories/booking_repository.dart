import '../entities/booking.dart';

/// Booking persistence contract. Methods throw `AppException` subtypes.
abstract interface class BookingRepository {
  Future<List<Booking>> fetchAll();
  Future<Booking> create(BookingRequest request);
  Future<Booking> cancel(String bookingId);
  Future<void> clear();
}
