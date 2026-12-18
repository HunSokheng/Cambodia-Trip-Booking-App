import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../domain/entities/booking.dart';

enum BookingDisplayState { requested, upcoming, completed, cancelled }

extension BookingDisplay on Booking {
  BookingDisplayState displayState(DateTime now) => switch (status) {
    BookingStatus.requested => BookingDisplayState.requested,
    BookingStatus.cancelled => BookingDisplayState.cancelled,
    _ when isUpcoming(now) => BookingDisplayState.upcoming,
    _ => BookingDisplayState.completed,
  };
}

extension on BookingDisplayState {
  String label(AppLocalizations l10n) => switch (this) {
    BookingDisplayState.requested => 'Requested',
    BookingDisplayState.upcoming => l10n.statusUpcoming,
    BookingDisplayState.completed => l10n.statusCompleted,
    BookingDisplayState.cancelled => l10n.statusCancelled,
  };
}

/// Status chip for a booking.
class BookingStatusChip extends StatelessWidget {
  const BookingStatusChip({required this.state, super.key});

  final BookingDisplayState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (state) {
      BookingDisplayState.requested || BookingDisplayState.upcoming => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      BookingDisplayState.completed => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      BookingDisplayState.cancelled => (
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        state.label(context.l10n),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class BookingCard extends StatelessWidget {
  const BookingCard({
    required this.booking,
    required this.trip,
    required this.now,
    super.key,
  });

  final Booking booking;
  final Trip? trip;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final formats = context.formats;
    final title = trip?.title ?? l10n.tripUnavailable;
    final state = booking.displayState(now);
    final date = formats.date(booking.departureDate);
    return Semantics(
      button: true,
      label: l10n.bookingCardSemantics(
        title,
        date,
        state.label(l10n),
        booking.reference,
      ),
      child: Card(
        child: InkWell(
          onTap: () => context.push(AppRoutes.booking(booking.id)),
          child: ExcludeSemantics(
            child: Opacity(
              opacity: state == BookingDisplayState.cancelled ? 0.7 : 1,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: SizedBox(
                        width: 84,
                        height: 84,
                        child: trip == null
                            ? ColoredBox(
                                color:
                                    theme.colorScheme.surfaceContainerHighest,
                                child: const Icon(Icons.image_not_supported),
                              )
                            : AppImage(trip!.imageAsset, cacheWidth: 250),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BookingStatusChip(state: state),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$date · '
                            '${l10n.adultCount(booking.request.travellers)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            booking.reference,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
