import '../../destinations/domain/entities/destination.dart';
import '../../trips/domain/entities/trip.dart';

/// Search criteria for the Explore screen.
class SearchQuery {
  const SearchQuery({this.text = '', this.category});

  final String text;
  final DestinationCategory? category;

  bool get isEmpty => text.trim().isEmpty && category == null;
}

/// Searches destinations and trips. Pure and synchronous: it works on data
/// already loaded, so results update instantly as the user types.
class SearchCatalog {
  const SearchCatalog();

  List<Destination> destinations(List<Destination> all, SearchQuery query) =>
      all
          .where((d) => query.category == null || d.category == query.category)
          .where((d) => d.matches(query.text))
          .toList();

  /// A trip matches on its own text, or on its destination's text/category.
  List<Trip> trips(
    List<Trip> all,
    Map<String, Destination> destinationsById,
    SearchQuery query,
  ) => all.where((t) {
    final dest = destinationsById[t.destinationId];
    if (query.category != null && dest?.category != query.category) {
      return false;
    }
    return t.matches(query.text) || (dest?.matches(query.text) ?? false);
  }).toList();
}
