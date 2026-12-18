import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/core_providers.dart';
import '../../../app/localization/l10n.dart';
import '../../../app/router/app_router.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/state_views.dart';
import '../../../shared/providers/catalog_providers.dart';
import '../../../shared/widgets/common.dart';
import '../../bookings/presentation/bookings_providers.dart';
import 'widgets/booking_widgets.dart';

/// Shown after a demo booking is saved.
class BookingConfirmationScreen extends ConsumerWidget {
  const BookingConfirmationScreen({required this.bookingId, super.key});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(appConfigProvider).useMockData) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(context.l10n.bookingNotFound)),
      );
    }
    final booking = ref.watch(bookingByIdProvider(bookingId));
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ref.watch(bookingsProvider).isLoading
            ? LoadingView(message: l10n.loadingBookings)
            : MessageView(
                icon: Icons.search_off,
                title: l10n.bookingNotFound,
                message: l10n.bookingNotFoundBody,
              ),
      );
    }
    final trip = ref.watch(tripProvider(booking.tripId)).value;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: l10n.close,
            icon: const Icon(Icons.close),
            onPressed: () => context.go(AppRoutes.home),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.xxl,
        ),
        children: [
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.6, end: 1),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 48,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              l10n.bookingSavedTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.bookingSavedBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                border: Border.all(color: scheme.outlineVariant),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: SelectableText(
                l10n.bookingReference(booking.reference),
                style: theme.textTheme.titleMedium?.copyWith(letterSpacing: 1),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (trip != null) ...[
            TripSummaryTile(trip: trip),
            const SizedBox(height: AppSpacing.md),
          ],
          BookingDetailsCard(trip: trip, request: booking.request),
          const SizedBox(height: AppSpacing.md),
          PriceSummaryCard(price: booking.request.price),
          const SizedBox(height: AppSpacing.lg),
          NoticeBanner(
            icon: Icons.science_outlined,
            message: l10n.notRealReminder(
              context.formats.date(booking.createdAt),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.go(AppRoutes.home),
                child: Text(l10n.navHome),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: FilledButton(
                onPressed: () => context.go(AppRoutes.bookings),
                child: Text(l10n.navBookings),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
