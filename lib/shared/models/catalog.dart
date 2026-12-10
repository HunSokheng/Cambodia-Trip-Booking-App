import 'package:meta/meta.dart';

import '../../features/destinations/domain/entities/destination.dart';
import '../../features/trips/domain/entities/trip.dart';

/// Destinations and trips loaded together, with fast lookups. Several
/// features (Home, Explore, Bookings) read from it.
@immutable
class Catalog {
  Catalog({required this.destinations, required this.trips})
    : destinationsById = {for (final d in destinations) d.id: d},
      _tripsById = {for (final t in trips) t.id: t};

  final List<Destination> destinations;
  final List<Trip> trips;
  final Map<String, Destination> destinationsById;
  final Map<String, Trip> _tripsById;

  Destination? destination(String id) => destinationsById[id];
  Trip? trip(String id) => _tripsById[id];

  List<Trip> tripsFor(String destinationId) =>
      trips.where((t) => t.destinationId == destinationId).toList();

  List<Destination> get featured =>
      destinations.where((d) => d.isFeatured).toList();

  /// Popular trips, best rated first.
  List<Trip> get popularTrips =>
      trips.where((t) => t.isPopular).toList()
        ..sort((a, b) => b.rating.compareTo(a.rating));

  /// Top 5 destinations by rating.
  List<Destination> get recommended => ([
    ...destinations,
  ]..sort((a, b) => b.rating.compareTo(a.rating))).take(5).toList();

  /// Lowest sample price among a destination's trips, or null if none.
  int? fromPrice(String destinationId) {
    final prices = tripsFor(destinationId).map((t) => t.pricePerPerson);
    return prices.isEmpty ? null : prices.reduce((a, b) => a < b ? a : b);
  }
}
