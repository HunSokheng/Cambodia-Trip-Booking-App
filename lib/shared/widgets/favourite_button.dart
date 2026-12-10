import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/localization/l10n.dart';
import '../../app/theme/app_tokens.dart';
import '../../features/favorites/presentation/favorites_providers.dart';

/// Heart toggle for saving a destination to favourites.
class FavouriteButton extends ConsumerWidget {
  const FavouriteButton({
    required this.destinationId,
    required this.destinationName,
    this.onPhoto = false,
    super.key,
  });

  final String destinationId;
  final String destinationName;
  final bool onPhoto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(isFavoriteProvider(destinationId));
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final button = IconButton(
      tooltip: saved
          ? l10n.unsaveDestination(destinationName)
          : l10n.saveDestination(destinationName),
      isSelected: saved,
      onPressed: () =>
          ref.read(favoritesProvider.notifier).toggle(destinationId),
      icon: AnimatedSwitcher(
        duration: AppDurations.fast,
        transitionBuilder: (child, anim) =>
            ScaleTransition(scale: anim, child: child),
        child: Icon(
          saved ? Icons.favorite : Icons.favorite_border,
          key: ValueKey(saved),
          color: onPhoto
              ? Colors.white
              : (saved ? scheme.primary : scheme.onSurfaceVariant),
        ),
      ),
    );
    if (!onPhoto) return button;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        shape: BoxShape.circle,
      ),
      child: button,
    );
  }
}
