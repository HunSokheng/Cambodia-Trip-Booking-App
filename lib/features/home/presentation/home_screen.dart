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
    final popular = catalog.popularTrips.take(4).toList();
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
        SliverToBoxAdapter(child: _FeaturedCarousel(catalog: catalog)),
        const SliverToBoxAdapter(child: _LocalHostsBanner()),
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
        SliverToBoxAdapter(child: SectionHeader(title: l10n.homeRecommended)),
        SliverToBoxAdapter(child: _RecommendedRow(catalog: catalog)),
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
        AppSpacing.lg,
        AppSpacing.page,
        AppSpacing.lg,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeGreeting(
                    fullName.isEmpty ? l10n.travellerDefaultName : fullName,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.homeTitle,
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Tooltip(
            message: l10n.openProfile,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => context.go(AppRoutes.profile),
              child: CircleAvatar(
                radius: 24,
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
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _submit(),
      decoration: InputDecoration(
        hintText: context.l10n.homeSearchHint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          tooltip: context.l10n.search,
          icon: const Icon(Icons.arrow_forward),
          onPressed: _submit,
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

class _FeaturedCarousel extends StatefulWidget {
  const _FeaturedCarousel({required this.catalog});

  final Catalog catalog;

  @override
  State<_FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<_FeaturedCarousel> {
  final _controller = PageController(viewportFraction: 0.86);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final featured = widget.catalog.featured;
    final width = MediaQuery.sizeOf(context).width;
    // Responsive height: taller on larger phones, capped for tablets.
    final height = (width * 0.95).clamp(300.0, 440.0);
    return Column(
      children: [
        SizedBox(
          height: height,
          child: PageView.builder(
            controller: _controller,
            padEnds: false,
            itemCount: featured.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, i) => Padding(
              padding: EdgeInsets.only(
                left: i == 0 ? AppSpacing.page : AppSpacing.sm,
                right: i == featured.length - 1 ? AppSpacing.page : 0,
              ),
              child: FeaturedDestinationCard(
                destination: featured[i],
                heroTag: 'featured-${featured[i].id}',
                fromPrice: widget.catalog.fromPrice(featured[i].id),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < featured.length; i++)
                AnimatedContainer(
                  duration: AppDurations.fast,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  height: 6,
                  width: i == _page ? 20 : 6,
                  decoration: BoxDecoration(
                    color: i == _page
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
        ),
      ],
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

class _RecommendedRow extends StatelessWidget {
  const _RecommendedRow({required this.catalog});

  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final items = catalog.recommended;
    // Grow the row with the user's text size so labels never clip.
    final textHeight = MediaQuery.textScalerOf(context).scale(40);
    return SizedBox(
      height: 150 + textHeight + AppSpacing.md * 2,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, i) => SizedBox(
          width: 176,
          child: DestinationTile(
            destination: items[i],
            heroTag: 'recommended-${items[i].id}',
          ),
        ),
      ),
    );
  }
}
