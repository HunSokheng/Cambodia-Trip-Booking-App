import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/router/app_router.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/app_image.dart';
import '../../../core/widgets/state_views.dart';
import '../../../shared/providers/catalog_providers.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/common.dart';
import '../../destinations/domain/entities/destination.dart';
import '../domain/entities/trip.dart';

class TripDetailsScreen extends ConsumerWidget {
  const TripDetailsScreen({required this.tripId, super.key});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView(
      value: ref.watch(catalogProvider),
      standalone: true,
      onRetry: () => ref.invalidate(catalogProvider),
      data: (catalog) {
        final trip = catalog.trip(tripId);
        if (trip == null) {
          return Scaffold(
            appBar: AppBar(),
            body: MessageView(
              icon: Icons.event_busy_outlined,
              title: context.l10n.tripNotAvailable,
              message: context.l10n.tripNotAvailableBody,
            ),
          );
        }
        return _TripDetails(
          trip: trip,
          destination: catalog.destination(trip.destinationId),
        );
      },
    );
  }
}

class _TripDetails extends StatelessWidget {
  const _TripDetails({required this.trip, required this.destination});

  final Trip trip;
  final Destination? destination;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final height = MediaQuery.sizeOf(context).height;
    final l10n = context.l10n;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: (height * 0.34).clamp(220.0, 340.0),
            pinned: true,
            foregroundColor: Colors.white,
            backgroundColor: scheme.surface,
            leading: Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                ),
                child: const BackButton(color: Colors.white),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  AppImage(
                    trip.imageAsset,
                    cacheWidth: 1000,
                    semanticLabel: l10n.photoOf(trip.title),
                  ),
                  const PhotoScrim(strength: 0.5),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ContentWidth(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.xl,
                  AppSpacing.page,
                  AppSpacing.xxl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (destination != null)
                      InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        onTap: () => context.push(
                          AppRoutes.destination(destination!.id),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.place_outlined,
                                size: 18,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '${destination!.name}, '
                                  '${destination!.province}',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: scheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    Semantics(
                      header: true,
                      child: Text(
                        trip.title,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    RatingLabel(
                      rating: trip.rating,
                      reviewCount: trip.reviewCount,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      trip.summary,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _FactsCard(trip: trip),
                    const SizedBox(height: AppSpacing.lg),
                    _HostCard(trip: trip),
                    SectionHeader(
                      title: l10n.itinerary,
                      padding: const EdgeInsets.only(
                        top: AppSpacing.xl,
                        bottom: AppSpacing.md,
                      ),
                    ),
                    _Itinerary(steps: trip.itinerary),
                    SectionHeader(
                      title: l10n.whatsIncluded,
                      padding: const EdgeInsets.only(
                        top: AppSpacing.xl,
                        bottom: AppSpacing.sm,
                      ),
                    ),
                    BulletList(trip.included),
                    const SizedBox(height: AppSpacing.md),
                    Text(l10n.notIncluded, style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    BulletList(
                      trip.notIncluded,
                      icon: Icons.remove_circle_outline,
                      iconColor: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    NoticeBanner(message: l10n.sampleListingNotice),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.formats.usd(trip.pricePerPerson),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                  Text(
                    l10n.perPersonSample,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            FilledButton.icon(
              onPressed: () => context.push(AppRoutes.book(trip.id)),
              icon: const Icon(Icons.event_available_outlined),
              label: Text(l10n.bookNow),
            ),
          ],
        ),
      ),
    );
  }
}

class _FactsCard extends StatelessWidget {
  const _FactsCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = context.formats;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Column(
          children: [
            InfoRow(
              icon: Icons.schedule,
              label: l10n.duration,
              value: trip.durationLabel,
            ),
            InfoRow(
              icon: Icons.departure_board_outlined,
              label: l10n.departure,
              value:
                  '${l10n.departureSchedule(formats.weekdays(trip.departureWeekdays), trip.departureTime)}'
                  '\n${trip.departurePoint}',
            ),
            InfoRow(
              icon: Icons.groups_outlined,
              label: l10n.groupSize,
              value: l10n.upToTravellers(trip.maxGroupSize),
            ),
            InfoRow(
              icon: Icons.translate,
              label: l10n.languages,
              value: trip.languages.join(', '),
            ),
          ],
        ),
      ),
    );
  }
}

class _HostCard extends StatelessWidget {
  const _HostCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: AppRadius.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: scheme.secondary,
            foregroundColor: scheme.onSecondary,
            child: Text(
              trip.hostName.characters.first,
              style: theme.textTheme.titleLarge?.copyWith(
                color: scheme.onSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.hostedBy(trip.hostName),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  trip.hostBio,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  context.l10n.localHostSample,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSecondaryContainer.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Vertical timeline of itinerary steps.
class _Itinerary extends StatelessWidget {
  const _Itinerary({required this.steps});

  final List<ItineraryStep> steps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 56,
                  child: Text(
                    steps[i].time,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ),
                Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 3),
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (i < steps.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: scheme.outlineVariant,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(steps[i].title, style: theme.textTheme.titleSmall),
                        const SizedBox(height: 2),
                        Text(
                          steps[i].detail,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
