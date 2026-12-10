import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/app_image.dart';
import '../../../core/widgets/state_views.dart';
import '../../../shared/models/catalog.dart';
import '../../../shared/providers/catalog_providers.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/category_icon.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/favourite_button.dart';
import '../../../shared/widgets/trip_card.dart';
import '../domain/entities/destination.dart';

class DestinationDetailsScreen extends ConsumerWidget {
  const DestinationDetailsScreen({
    required this.destinationId,
    this.heroTag,
    super.key,
  });

  final String destinationId;
  final String? heroTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView(
      value: ref.watch(catalogProvider),
      standalone: true,
      onRetry: () => ref.invalidate(catalogProvider),
      data: (catalog) {
        final destination = catalog.destination(destinationId);
        if (destination == null) {
          return Scaffold(
            appBar: AppBar(),
            body: MessageView(
              icon: Icons.wrong_location_outlined,
              title: context.l10n.destinationNotFound,
              message: context.l10n.destinationNotFoundBody,
            ),
          );
        }
        return Scaffold(
          body: _DestinationBody(
            destination: destination,
            catalog: catalog,
            heroTag: heroTag,
          ),
        );
      },
    );
  }
}

class _DestinationBody extends StatelessWidget {
  const _DestinationBody({
    required this.destination,
    required this.catalog,
    this.heroTag,
  });

  final Destination destination;
  final Catalog catalog;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final trips = catalog.tripsFor(destination.id);
    final height = MediaQuery.sizeOf(context).height;
    final image = AppImage(
      destination.imageAsset,
      cacheWidth: 1000,
      semanticLabel: l10n.photoOf(destination.name),
    );

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: (height * 0.42).clamp(260.0, 420.0),
          pinned: true,
          stretch: true,
          foregroundColor: Colors.white,
          backgroundColor: theme.colorScheme.surface,
          actions: [
            FavouriteButton(
              destinationId: destination.id,
              destinationName: destination.name,
              onPhoto: true,
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          leading: const Padding(
            padding: EdgeInsets.all(AppSpacing.xs),
            child: _PhotoBackButton(),
          ),
          flexibleSpace: FlexibleSpaceBar(
            stretchModes: const [StretchMode.zoomBackground],
            background: Stack(
              fit: StackFit.expand,
              children: [
                if (heroTag != null)
                  Hero(tag: heroTag!, child: image)
                else
                  image,
                const PhotoScrim(strength: 0.55),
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
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Pill(
                        label: context.formats.category(destination.category),
                        icon: destination.category.icon,
                      ),
                      RatingLabel(
                        rating: destination.rating,
                        reviewCount: destination.reviewCount,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Semantics(
                    header: true,
                    child: Text(
                      destination.name,
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${destination.khmerName} · ${destination.province}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    destination.tagline,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    destination.description,
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                  ),
                  SectionHeader(
                    title: l10n.travelInfo,
                    padding: const EdgeInsets.only(
                      top: AppSpacing.xl,
                      bottom: AppSpacing.sm,
                    ),
                  ),
                  InfoRow(
                    icon: Icons.wb_sunny_outlined,
                    label: l10n.bestTimeToVisit,
                    value: destination.bestTimeToVisit,
                  ),
                  InfoRow(
                    icon: Icons.calendar_month_outlined,
                    label: l10n.suggestedStay,
                    value: destination.suggestedStay,
                  ),
                  InfoRow(
                    icon: Icons.directions_bus_outlined,
                    label: l10n.gettingThere,
                    value: destination.gettingThere,
                  ),
                  InfoRow(
                    icon: Icons.confirmation_number_outlined,
                    label: l10n.entry,
                    value: destination.entryInfo,
                  ),
                  SectionHeader(
                    title: l10n.highlights,
                    padding: const EdgeInsets.only(
                      top: AppSpacing.xl,
                      bottom: AppSpacing.sm,
                    ),
                  ),
                  BulletList(
                    destination.highlights,
                    icon: Icons.auto_awesome_outlined,
                  ),
                  SectionHeader(
                    title: l10n.localTips,
                    padding: const EdgeInsets.only(
                      top: AppSpacing.xl,
                      bottom: AppSpacing.sm,
                    ),
                  ),
                  BulletList(
                    destination.travelTips,
                    icon: Icons.lightbulb_outline,
                    iconColor: theme.colorScheme.secondary,
                  ),
                  SectionHeader(
                    title: l10n.tripsAndExperiences(trips.length),
                    padding: const EdgeInsets.only(
                      top: AppSpacing.xl,
                      bottom: AppSpacing.md,
                    ),
                  ),
                  if (trips.isEmpty)
                    NoticeBanner(message: l10n.noTripsHere)
                  else
                    for (final trip in trips)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: TripCard(trip: trip),
                      ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Back button that stays legible on top of a photo.
class _PhotoBackButton extends StatelessWidget {
  const _PhotoBackButton();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        shape: BoxShape.circle,
      ),
      child: const BackButton(color: Colors.white),
    );
  }
}
