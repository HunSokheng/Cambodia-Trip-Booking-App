import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/router/app_router.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../shared/models/catalog.dart';
import '../../../shared/providers/catalog_providers.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/category_icon.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/destination_cards.dart';
import '../../../shared/widgets/trip_card.dart';
import '../../destinations/domain/entities/destination.dart';
import '../../explore/domain/search_catalog.dart';
import '../../explore/presentation/explore_providers.dart';
import '../../profile/presentation/profile_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AsyncValueView(
          value: ref.watch(catalogProvider),
          loadingMessage: context.l10n.catalogLoading,
          errorTitle: context.l10n.catalogErrorTitle,
          onRetry: () => ref.invalidate(catalogProvider),
          data: (catalog) => RefreshIndicator(
            onRefresh: () => ref.refresh(catalogProvider.future),
            child: _HomeContent(catalog: catalog),
          ),
        ),
      ),
    );
  }
}

/// Opens the Explore tab with [filter] applied.
void openExplore(
  BuildContext context,
  WidgetRef ref, [
  ExploreFilter filter = const ExploreFilter(),
]) {
  ref.read(exploreFilterProvider.notifier).apply(filter);
  context.go(AppRoutes.explore);
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent({required this.catalog});

  final Catalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final destinations = catalog.recommended;
    final popular = catalog.popularTrips.take(3).toList();
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: _Header()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: _HomeSearchField(
              onSubmitted: (q) => openExplore(
                context,
                ref,
                ExploreFilter(query: SearchQuery(text: q)),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: _CategoryStrip(
            onSelected: (c) => openExplore(
              context,
              ref,
              ExploreFilter(query: SearchQuery(category: c)),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SectionHeader(
            title: l10n.homeFeatured,
            actionLabel: l10n.seeAll,
            onAction: () => openExplore(context, ref),
          ),
        ),
        SliverToBoxAdapter(
          child: _PopularDestinationsRow(destinations: destinations),
        ),
        SliverToBoxAdapter(
          child: SectionHeader(
            title: l10n.homePopularTrips,
            actionLabel: l10n.seeAll,
            onAction: () =>
                openExplore(context, ref, const ExploreFilter(showTrips: true)),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          sliver: SliverList.separated(
            itemCount: popular.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, i) => TripCard(
              trip: popular[i],
              subtitle: catalog.destination(popular[i].destinationId)?.name,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: _LocalHostsBanner()),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
      ],
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final fullName = ref.watch(profileProvider).value?.fullName ?? '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.xl,
        AppSpacing.page,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.location_on_rounded,
                color: theme.colorScheme.primary,
                size: 27,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'TripLocal',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Tooltip(
                message: l10n.openProfile,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => context.go(AppRoutes.profile),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    foregroundColor: theme.colorScheme.onPrimaryContainer,
                    child: fullName.isEmpty
                        ? const Icon(Icons.person_outline)
                        : Text(_initials(fullName)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            header: true,
            child: Text(l10n.homeTitle, style: theme.textTheme.headlineMedium),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.homeSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  return parts.take(2).map((p) => p.characters.first.toUpperCase()).join();
}

class _HomeSearchField extends StatefulWidget {
  const _HomeSearchField({required this.onSubmitted});

  final ValueChanged<String> onSubmitted;

  @override
  State<_HomeSearchField> createState() => _HomeSearchFieldState();
}

class _HomeSearchFieldState extends State<_HomeSearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    widget.onSubmitted(_controller.text.trim());
    _controller.clear();
    setState(() {});
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      onChanged: (_) => setState(() {}),
      onSubmitted: (_) => _submit(),
      decoration: InputDecoration(
        hintText: context.l10n.homeSearchHint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? IconButton(
                tooltip: context.l10n.search,
                icon: const Icon(Icons.arrow_forward),
                onPressed: _submit,
              )
            : IconButton(
                tooltip: context.l10n.clearSearch,
                icon: const Icon(Icons.close),
                onPressed: () {
                  _controller.clear();
                  setState(() {});
                },
              ),
      ),
    );
  }
}

class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip({required this.onSelected});

  final ValueChanged<DestinationCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.lg,
        AppSpacing.page,
        0,
      ),
      child: Row(
        children: [
          for (final c in DestinationCategory.values)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: ActionChip(
                avatar: Icon(c.icon, size: 18),
                label: Text(context.formats.category(c)),
                onPressed: () => onSelected(c),
              ),
            ),
        ],
      ),
    );
  }
}

/// Highlights the TripLocal concept: every experience is led by a local.
class _LocalHostsBanner extends StatelessWidget {
  const _LocalHostsBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.xl,
        AppSpacing.page,
        0,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: AppRadius.card,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: scheme.secondary,
              foregroundColor: scheme.onSecondary,
              child: const Icon(Icons.handshake_outlined),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.homeLocalsTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.homeLocalsBody,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularDestinationsRow extends StatelessWidget {
  const _PopularDestinationsRow({required this.destinations});

  final List<Destination> destinations;

  @override
  Widget build(BuildContext context) {
    // Grow the row with the user's text size so labels never clip.
    final textHeight = MediaQuery.textScalerOf(context).scale(40);
    return SizedBox(
      height: 150 + textHeight + AppSpacing.md * 2,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        itemCount: destinations.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, i) => SizedBox(
          width: 160,
          child: DestinationTile(
            destination: destinations[i],
            heroTag: 'home-${destinations[i].id}',
          ),
        ),
      ),
    );
  }
}
