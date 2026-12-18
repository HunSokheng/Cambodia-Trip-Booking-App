import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../shared/widgets/common.dart';
import '../../../bookings/domain/entities/booking.dart';
import '../../../trips/domain/entities/trip.dart';

/// Compact trip header used throughout the booking flow.
class TripSummaryTile extends StatelessWidget {
  const TripSummaryTile({required this.trip, this.trailing, super.key});

  final Trip trip;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: SizedBox(
                width: 64,
                height: 64,
                child: AppImage(trip.imageAsset, cacheWidth: 200),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trip.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.durationAndTime(
                      trip.durationLabel,
                      trip.departureTime,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// "Step 1 of 2" progress label.
class StepLabel extends StatelessWidget {
  const StepLabel({
    required this.step,
    required this.total,
    required this.title,
    super.key,
  });

  final int step;
  final int total;
  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return Semantics(
      label: l10n.stepSemantics(step, total, title),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.stepLabel(step, total),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.primary,
                letterSpacing: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: step / total,
                minHeight: 6,
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Trip date, meeting point, travellers and contact details.
class BookingDetailsCard extends StatelessWidget {
  const BookingDetailsCard({
    required this.trip,
    required this.request,
    super.key,
  });

  final Trip? trip;
  final BookingRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = context.formats;
    final date = formats.date(request.departureDate);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Column(
          children: [
            InfoRow(
              icon: Icons.event_outlined,
              label: l10n.departure,
              value: trip == null
                  ? date
                  : l10n.departureAt(date, trip!.departureTime),
            ),
            if (trip != null)
              InfoRow(
                icon: Icons.place_outlined,
                label: l10n.meetingPoint,
                value: trip!.departurePoint,
              ),
            InfoRow(
              icon: Icons.groups_outlined,
              label: l10n.travellers,
              value: l10n.adultCount(request.travellers),
            ),
            InfoRow(
              icon: Icons.person_outline,
              label: l10n.leadTraveller,
              value:
                  '${request.contact.fullName}\n${request.contact.email}\n'
                  '${request.contact.phone}',
            ),
            if (request.paymentMethod case final method?)
              InfoRow(
                icon: Icons.payment_outlined,
                label: l10n.paymentMethod,
                value: switch (method) {
                  DemoPaymentMethod.card => l10n.paymentCard,
                  DemoPaymentMethod.abaPay => l10n.paymentAbaPay,
                  DemoPaymentMethod.wingPay => l10n.paymentWingPay,
                  DemoPaymentMethod.cashOnPickup => l10n.paymentCashPickup,
                },
              ),
            if (request.specialRequests.isNotEmpty)
              InfoRow(
                icon: Icons.notes_outlined,
                label: l10n.specialRequestsLabel,
                value: request.specialRequests,
              ),
          ],
        ),
      ),
    );
  }
}

/// Price breakdown with subtotal, service fee and total.
class PriceSummaryCard extends ConsumerWidget {
  const PriceSummaryCard({required this.price, super.key});

  final PriceBreakdown price;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demo = ref.watch(appConfigProvider).useMockData;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final formats = context.formats;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            _line(
              context,
              l10n.priceLine(
                formats.usd(price.unitPrice),
                l10n.adultCount(price.travellers),
              ),
              formats.usd(price.subtotal),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (demo)
              _line(
                context,
                l10n.serviceFee((PriceBreakdown.serviceFeeRate * 100).round()),
                formats.usd(price.serviceFee),
              ),
            const Divider(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: Text(l10n.total, style: theme.textTheme.titleMedium),
                ),
                Text(
                  formats.usd(demo ? price.total : price.subtotal),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(value, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
