import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/state_views.dart';
import '../../../shared/models/catalog.dart';
import '../../../shared/providers/catalog_providers.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/category_icon.dart';
import '../../../shared/widgets/destination_cards.dart';
import '../../../shared/widgets/trip_card.dart';
import '../../destinations/domain/entities/destination.dart';
import '../../trips/domain/entities/trip.dart';
import 'explore_providers.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  late final _search = TextEditingController(
    text: ref.read(exploreFilterProvider).query.text,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Keep the text field in step when another tab sets the filter.
    ref.listen(exploreFilterProvider.select((f) => f.query.text), (_, text) {
      if (_search.text != text) _search.text = text;
    });
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.exploreTitle)),
      body: AsyncValueView(
        value: ref.watch(catalogProvider),
        loadingMessage: context.l10n.catalogLoading,
        errorTitle: context.l10n.catalogErrorTitle,
        onRetry: () => ref.invalidate(catalogProvider),
        data: (catalog) => Column(
          children: [
            _Filters(search: _search),
            Expanded(child: _Results(catalog: catalog)),
          ],
        ),
      ),
    );
  }
}

class _Filters extends ConsumerWidget {
  const _Filters({required this.search});

  final TextEditingController search;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(exploreFilterProvider);
    final notifier = ref.read(exploreFilterProvider.notifier);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          child: TextField(
            controller: search,
            textInputAction: TextInputAction.search,
            onChanged: notifier.setText,
            decoration: InputDecoration(
              hintText: l10n.exploreSearchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: filter.query.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.clearSearch,
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        search.clear();
                        notifier.setText('');
                      },
                    ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.md,
            AppSpacing.page,
            0,
          ),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(l10n.exploreDestinations),
                  icon: const Icon(Icons.place_outlined),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(l10n.exploreTrips),
                  icon: const Icon(Icons.map_outlined),
                ),
              ],
              selected: {filter.showTrips},
              onSelectionChanged: (s) => notifier.setShowTrips(s.first),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.md,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: ChoiceChip(
                  label: Text(l10n.filterAll),
                  selected: filter.query.category == null,
                  onSelected: (_) => notifier.setCategory(null),
                ),
              ),
              for (final c in DestinationCategory.values)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: ChoiceChip(
                    avatar: Icon(c.icon, size: 18),
                    label: Text(context.formats.category(c)),
                    selected: filter.query.category == c,
                    onSelected: (selected) =>
                        notifier.setCategory(selected ? c : null),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.catalog});

  final Catalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showTrips = ref.watch(
      exploreFilterProvider.select((f) => f.showTrips),
    );
    final hasFilters = ref.watch(
      exploreFilterProvider.select(
        (f) => f.query.text.trim().isNotEmpty || f.query.category != null,
      ),
    );
    final l10n = context.l10n;

    final Widget results;
    if (showTrips) {
      final trips = ref.watch(tripResultsProvider).value ?? const <Trip>[];
      results = trips.isEmpty
          ? _NoResults(title: l10n.noTripsFound, hasFilters: hasFilters)
          : ListView.separated(
              key: const PageStorageKey('explore-trips'),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.sm,
                AppSpacing.page,
                AppSpacing.xxl,
              ),
              itemCount: trips.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, i) => i == 0
                  ? _ResultCount(l10n.tripCount(trips.length))
                  : TripCard(
                      trip: trips[i - 1],
                      subtitle: catalog
                          .destination(trips[i - 1].destinationId)
                          ?.name,
                    ),
            );
    } else {
      final destinations =
          ref.watch(destinationResultsProvider).value ?? const <Destination>[];
      final textHeight = MediaQuery.textScalerOf(context).scale(40);
      results = destinations.isEmpty
          ? _NoResults(title: l10n.noDestinationsFound, hasFilters: hasFilters)
          : CustomScrollView(
              key: const PageStorageKey('explore-destinations'),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    AppSpacing.sm,
                    AppSpacing.page,
                    AppSpacing.md,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: _ResultCount(
                      l10n.destinationCount(destinations.length),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    0,
                    AppSpacing.page,
                    AppSpacing.xxl,
                  ),
                  sliver: SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 260,
                      mainAxisExtent: 150 + textHeight + AppSpacing.md * 2,
                      mainAxisSpacing: AppSpacing.md,
                      crossAxisSpacing: AppSpacing.md,
                    ),
                    itemCount: destinations.length,
                    itemBuilder: (context, i) => DestinationTile(
                      destination: destinations[i],
                      heroTag: 'explore-${destinations[i].id}',
                    ),
                  ),
                ),
              ],
            );
    }

    return AnimatedSwitcher(
      duration: AppDurations.fast,
      child: KeyedSubtree(key: ValueKey(showTrips), child: results),
    );
  }
}

class _NoResults extends ConsumerWidget {
  const _NoResults({required this.title, required this.hasFilters});

  final String title;
  final bool hasFilters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return MessageView(
      icon: Icons.search_off,
      title: title,
      message: hasFilters ? l10n.noResultsHint : l10n.nothingHereYet,
      actionLabel: hasFilters ? l10n.clearFilters : null,
      onAction: hasFilters
          ? ref.read(exploreFilterProvider.notifier).clearFilters
          : null,
    );
  }
}

class _ResultCount extends StatelessWidget {
  const _ResultCount(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Text(
        label,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
