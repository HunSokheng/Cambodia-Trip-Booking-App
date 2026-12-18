import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/router/app_router.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/widgets/state_views.dart';
import '../../../shared/providers/catalog_providers.dart';
import '../../../shared/widgets/common.dart';
import '../../booking_flow/presentation/widgets/booking_widgets.dart';
import '../domain/entities/booking.dart';
import 'bookings_providers.dart';
import 'widgets/booking_card.dart';

class BookingDetailsScreen extends ConsumerStatefulWidget {
  const BookingDetailsScreen({required this.bookingId, super.key});

  final String bookingId;

  @override
  ConsumerState<BookingDetailsScreen> createState() =>
      _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends ConsumerState<BookingDetailsScreen> {
  bool _cancelling = false;

  Future<void> _cancel(Booking booking) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.event_busy_outlined),
        title: Text(l10n.cancelDialogTitle),
        content: Text(l10n.cancelDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.keepBooking),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.cancelBooking),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _cancelling = true);
    final messenger = ScaffoldMessenger.of(context);
    final formats = context.formats;
    try {
      await ref.read(bookingsProvider.notifier).cancel(booking);
      messenger.showSnackBar(SnackBar(content: Text(l10n.bookingCancelled)));
    } on Object catch (e, st) {
      AppLogger.error('booking.cancelFailed', error: e, stackTrace: st);
      messenger.showSnackBar(SnackBar(content: Text(formats.error(e))));
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final booking = ref.watch(bookingByIdProvider(widget.bookingId));
    if (booking == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ref.watch(bookingsProvider).isLoading
            ? LoadingView(message: l10n.loadingBookings)
            : MessageView(
                icon: Icons.search_off,
                title: l10n.bookingNotFound,
                message: l10n.bookingRemovedBody,
              ),
      );
    }
    final trip = ref.watch(tripProvider(booking.tripId)).value;
    final state = booking.displayState(ref.watch(clockProvider)());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bookingDetailsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.sm,
          AppSpacing.page,
          AppSpacing.xxl,
        ),
        children: [
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  booking.reference,
                  style: theme.textTheme.titleLarge?.copyWith(letterSpacing: 1),
                ),
              ),
              BookingStatusChip(state: state),
            ],
          ),
          Text(
            l10n.bookedOn(context.formats.date(booking.createdAt)),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (trip != null)
            TripSummaryTile(
              trip: trip,
              trailing: IconButton(
                tooltip: l10n.viewTrip,
                icon: const Icon(Icons.chevron_right),
                onPressed: () => context.push(AppRoutes.trip(trip.id)),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          BookingDetailsCard(trip: trip, request: booking.request),
          const SizedBox(height: AppSpacing.md),
          PriceSummaryCard(price: booking.request.price),
          const SizedBox(height: AppSpacing.lg),
          NoticeBanner(
            icon: Icons.science_outlined,
            message: booking.status == BookingStatus.requested
                ? 'Requested · Unpaid'
                : booking.reference.startsWith('REQ-')
                ? l10n.statusCancelled
                : l10n.demoStoredNotice,
          ),
          if (booking.isUpcoming(ref.watch(clockProvider)())) ...[
            const SizedBox(height: AppSpacing.xl),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
                side: BorderSide(color: theme.colorScheme.error),
              ),
              onPressed: _cancelling ? null : () => _cancel(booking),
              icon: const Icon(Icons.event_busy_outlined),
              label: Text(_cancelling ? l10n.cancelling : l10n.cancelBooking),
            ),
          ],
        ],
      ),
    );
  }
}
