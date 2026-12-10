import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/router/app_router.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/state_views.dart';
import '../../../shared/providers/catalog_providers.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/destination_cards.dart';
import '../../explore/presentation/explore_providers.dart';
import 'favorites_providers.dart';

class SavedDestinationsScreen extends ConsumerWidget {
  const SavedDestinationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final saved = ref.watch(favoritesProvider).value ?? const <String>{};
    return Scaffold(
      appBar: AppBar(title: Text(l10n.savedDestinations)),
      body: AsyncValueView(
        value: ref.watch(catalogProvider),
        onRetry: () => ref.invalidate(catalogProvider),
        data: (catalog) {
          final items = catalog.destinations
              .where((d) => saved.contains(d.id))
              .toList();
          if (items.isEmpty) {
            return MessageView(
              icon: Icons.favorite_border,
              title: l10n.nothingSavedTitle,
              message: l10n.nothingSavedBody,
              actionLabel: l10n.exploreDestinationsAction,
              onAction: () {
                ref
                    .read(exploreFilterProvider.notifier)
                    .apply(const ExploreFilter());
                context.go(AppRoutes.explore);
              },
            );
          }
          final textHeight = MediaQuery.textScalerOf(context).scale(40);
          return GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.page),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 260,
              mainAxisExtent: 150 + textHeight + AppSpacing.md * 2,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) => DestinationTile(
              destination: items[i],
              heroTag: 'saved-${items[i].id}',
            ),
          );
        },
      ),
    );
  }
}
