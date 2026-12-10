import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/localization/l10n.dart';
import '../../app/router/app_router.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/widgets/app_image.dart';
import '../../features/destinations/domain/entities/destination.dart';
import 'category_icon.dart';
import 'common.dart';
import 'favourite_button.dart';

/// Large photo card with overlaid text, used in the Home "Featured" carousel.
class FeaturedDestinationCard extends StatelessWidget {
  const FeaturedDestinationCard({
    super.key,
    required this.destination,
    required this.heroTag,
    this.fromPrice,
  });

  final Destination destination;
  final String heroTag;
  final int? fromPrice;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label:
          '${destination.name}, ${destination.province}. '
          '${destination.tagline}',
      child: Card(
        child: InkWell(
          onTap: () => context.push(
            AppRoutes.destination(destination.id),
            extra: heroTag,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(tag: heroTag, child: AppImage(destination.imageAsset)),
              const PhotoScrim(),
              Positioned(
                top: AppSpacing.md,
                left: AppSpacing.md,
                child: Pill(
                  label: context.formats.category(destination.category),
                  icon: destination.category.icon,
                  onPhoto: true,
                ),
              ),
              Positioned(
                top: AppSpacing.xs,
                right: AppSpacing.xs,
                child: FavouriteButton(
                  destinationId: destination.id,
                  destinationName: destination.name,
                  onPhoto: true,
                ),
              ),
              Positioned(
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                bottom: AppSpacing.lg,
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        destination.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.headlineSmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 16,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              destination.province,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodyMedium?.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                          ),
                          RatingLabel(
                            rating: destination.rating,
                            color: Colors.white,
                          ),
                        ],
                      ),
                      if (fromPrice != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          context.l10n.tripsFrom(
                            context.formats.usd(fromPrice!),
                          ),
                          style: text.labelLarge?.copyWith(color: Colors.white),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact photo-on-top card used in grids and horizontal lists.
class DestinationTile extends StatelessWidget {
  const DestinationTile({
    super.key,
    required this.destination,
    required this.heroTag,
  });

  final Destination destination;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: '${destination.name}, ${destination.province}',
      child: Card(
        child: InkWell(
          onTap: () => context.push(
            AppRoutes.destination(destination.id),
            extra: heroTag,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: heroTag,
                      child: AppImage(destination.imageAsset, cacheWidth: 600),
                    ),
                    Positioned(
                      top: AppSpacing.xs,
                      right: AppSpacing.xs,
                      child: FavouriteButton(
                        destinationId: destination.id,
                        destinationName: destination.name,
                        onPhoto: true,
                      ),
                    ),
                  ],
                ),
              ),
              ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        destination.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              destination.province,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          RatingLabel(
                            rating: destination.rating,
                            compact: true,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
