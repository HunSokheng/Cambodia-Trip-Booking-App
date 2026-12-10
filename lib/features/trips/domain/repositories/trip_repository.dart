import '../entities/trip.dart';

/// Source of bookable trips.
abstract interface class TripRepository {
  /// Throws an `AppException` subtype on failure.
  Future<List<Trip>> fetchAll();
}
