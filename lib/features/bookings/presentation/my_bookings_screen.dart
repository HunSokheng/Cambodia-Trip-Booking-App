import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/router/app_router.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/widgets/state_views.dart';
import '../../../shared/providers/catalog_providers.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../explore/presentation/explore_providers.dart';
import '../domain/entities/booking.dart';
import 'bookings_providers.dart';
import 'widgets/booking_card.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final groups = ref.watch(bookingGroupsProvider);
    String label(String name, List<Booking>? list) =>
        list == null || list.isEmpty
        ? name
        : l10n.tabWithCount(name, list.length);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.navBookings),
          bottom: TabBar(
            tabs: [
              Tab(text: label(l10n.tabUpcoming, groups.value?.upcoming)),
              Tab(text: label(l10n.tabPast, groups.value?.past)),
              Tab(text: label(l10n.tabCancelled, groups.value?.cancelled)),
            ],
          ),
        ),
        body: AsyncValueView(
          value: groups,
          loadingMessage: l10n.loadingBookings,
          onRetry: () => ref.invalidate(bookingsProvider),
          data: (g) => TabBarView(
            children: [
              _BookingList(
                bookings: g.upcoming,
                empty: MessageView(
                  icon: Icons.luggage_outlined,
                  title: l10n.noUpcomingTitle,
                  message: l10n.noUpcomingBody,
                  actionLabel: l10n.findTrip,
                  onAction: () {
                    ref
                        .read(exploreFilterProvider.notifier)
                        .apply(const ExploreFilter(showTrips: true));
                    context.go(AppRoutes.explore);
                  },
                ),
              ),
              _BookingList(
                bookings: g.past,
                empty: MessageView(
                  icon: Icons.history,
                  title: l10n.noPastTitle,
                  message: l10n.noPastBody,
                ),
              ),
              _BookingList(
                bookings: g.cancelled,
                empty: MessageView(
                  icon: Icons.event_busy_outlined,
                  title: l10n.noCancelledTitle,
                  message: l10n.noCancelledBody,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingList extends ConsumerWidget {
  const _BookingList({required this.bookings, required this.empty});

  final List<Booking> bookings;
  final Widget empty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (bookings.isEmpty) return empty;
    final catalog = ref.watch(catalogProvider).value;
    final now = ref.watch(clockProvider)();
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.page),
      itemCount: bookings.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, i) => BookingCard(
        booking: bookings[i],
        trip: catalog?.trip(bookings[i].tripId),
        now: now,
      ),
    );
  }
}
