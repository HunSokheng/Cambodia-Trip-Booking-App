import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/favorites_repository.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => FavoritesRepository(ref.watch(preferencesStoreProvider)),
);

final favoritesProvider = AsyncNotifierProvider<FavoritesNotifier, Set<String>>(
  FavoritesNotifier.new,
);

class FavoritesNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() => ref.watch(favoritesRepositoryProvider).load();

  Future<void> toggle(String destinationId) async {
    final next = {...state.value ?? const <String>{}};
    if (!next.remove(destinationId)) next.add(destinationId);
    state = AsyncData(next);
    await ref.read(favoritesRepositoryProvider).save(next);
  }

  Future<void> clear() async {
    await ref.read(favoritesRepositoryProvider).clear();
    state = const AsyncData({});
  }
}

/// Whether one destination is saved (rebuilds only that heart icon).
final isFavoriteProvider = Provider.family<bool, String>(
  (ref, id) => ref.watch(favoritesProvider).value?.contains(id) ?? false,
);
