import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';

import '../../../shared/providers/catalog_providers.dart';
import '../../destinations/domain/entities/destination.dart';
import '../../trips/domain/entities/trip.dart';
import '../domain/search_catalog.dart';

/// Explore screen filter state. Other tabs (e.g. Home search) set it before
/// navigating to Explore.
@immutable
class ExploreFilter {
  const ExploreFilter({
    this.query = const SearchQuery(),
    this.showTrips = false,
  });

  final SearchQuery query;
  final bool showTrips;

  ExploreFilter copyWith({SearchQuery? query, bool? showTrips}) =>
      ExploreFilter(
        query: query ?? this.query,
        showTrips: showTrips ?? this.showTrips,
      );
}

final exploreFilterProvider =
    NotifierProvider<ExploreFilterNotifier, ExploreFilter>(
      ExploreFilterNotifier.new,
    );

class ExploreFilterNotifier extends Notifier<ExploreFilter> {
  @override
  ExploreFilter build() => const ExploreFilter();

  void setText(String text) => state = state.copyWith(
    query: SearchQuery(text: text, category: state.query.category),
  );

  void setCategory(DestinationCategory? category) => state = state.copyWith(
    query: SearchQuery(text: state.query.text, category: category),
  );

  void setShowTrips(bool value) => state = state.copyWith(showTrips: value);

  void clearFilters() => state = state.copyWith(query: const SearchQuery());

  /// Replaces everything, e.g. when Home opens Explore.
  void apply(ExploreFilter filter) => state = filter;
}

final searchCatalogProvider = Provider((ref) => const SearchCatalog());

final destinationResultsProvider = Provider<AsyncValue<List<Destination>>>((
  ref,
) {
  final query = ref.watch(exploreFilterProvider.select((f) => f.query));
  final search = ref.watch(searchCatalogProvider);
  return ref
      .watch(catalogProvider)
      .whenData((c) => search.destinations(c.destinations, query));
});

final tripResultsProvider = Provider<AsyncValue<List<Trip>>>((ref) {
  final query = ref.watch(exploreFilterProvider.select((f) => f.query));
  final search = ref.watch(searchCatalogProvider);
  return ref
      .watch(catalogProvider)
      .whenData((c) => search.trips(c.trips, c.destinationsById, query));
});
