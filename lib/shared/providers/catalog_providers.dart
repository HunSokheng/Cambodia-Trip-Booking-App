import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/core_providers.dart';
import '../../features/destinations/data/destination_repository_impl.dart';
import '../../features/destinations/domain/entities/destination.dart';
import '../../features/destinations/domain/repositories/destination_repository.dart';
import '../../features/trips/data/trip_repository_impl.dart';
import '../../features/trips/domain/entities/trip.dart';
import '../../features/trips/domain/repositories/trip_repository.dart';
import '../models/catalog.dart';

final destinationRepositoryProvider = Provider<DestinationRepository>(
  (ref) => DestinationRepositoryImpl(ref.watch(jsonAssetSourceProvider)),
);

final tripRepositoryProvider = Provider<TripRepository>(
  (ref) => TripRepositoryImpl(ref.watch(jsonAssetSourceProvider)),
);

/// Destinations + trips, loaded once and cached. `ref.invalidate` to reload
/// (pull-to-refresh, "Try again").
final catalogProvider = FutureProvider<Catalog>((ref) async {
  final destinations = await ref
      .watch(destinationRepositoryProvider)
      .fetchAll();
  final trips = await ref.watch(tripRepositoryProvider).fetchAll();
  return Catalog(destinations: destinations, trips: trips);
});

/// A single destination; `null` data means "not found".
final destinationProvider = Provider.family<AsyncValue<Destination?>, String>(
  (ref, id) => ref.watch(catalogProvider).whenData((c) => c.destination(id)),
);

/// A single trip; `null` data means "not found".
final tripProvider = Provider.family<AsyncValue<Trip?>, String>(
  (ref, id) => ref.watch(catalogProvider).whenData((c) => c.trip(id)),
);
