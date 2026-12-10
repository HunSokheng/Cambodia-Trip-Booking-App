import '../entities/destination.dart';

/// Source of destinations. Implementations: bundled sample data today, a
/// remote API later.
abstract interface class DestinationRepository {
  /// Throws an `AppException` subtype on failure.
  Future<List<Destination>> fetchAll();
}
