import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/router/app_router.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/state_views.dart';
import '../../../shared/providers/catalog_providers.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/common.dart';
import '../../bookings/domain/entities/booking.dart';
import '../../bookings/presentation/bookings_providers.dart';
import '../../trips/domain/entities/trip.dart';
import 'widgets/booking_widgets.dart';

/// Step 2: review everything before saving the (demo) booking.
class BookingReviewScreen extends ConsumerWidget {
  const BookingReviewScreen({required this.tripId, super.key});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(bookingDraftProvider);
    return AsyncValueView(
      value: ref.watch(tripProvider(tripId)),
      standalone: true,
      onRetry: () => ref.invalidate(catalogProvider),
      data: (trip) {
        if (trip == null || draft == null || draft.tripId != tripId) {
          // Opened without a draft (e.g. restored from a deep link).
          return Scaffold(
            appBar: AppBar(),
            body: MessageView(
              icon: Icons.edit_calendar_outlined,
              title: context.l10n.tripNotAvailable,
              message: context.l10n.tripNotAvailableBody,
            ),
          );
        }
        return _Review(trip: trip, request: draft);
      },
    );
  }
}

class _Review extends ConsumerStatefulWidget {
  const _Review({required this.trip, required this.request});

  final Trip trip;
  final BookingRequest request;

  @override
  ConsumerState<_Review> createState() => _ReviewState();
}

class _ReviewState extends ConsumerState<_Review> {
  bool _acknowledged = false;
  bool _submitting = false;
  String? _error;

  Future<void> _confirm() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final booking = await ref
          .read(bookingsProvider.notifier)
          .create(widget.trip, widget.request);
      if (!mounted) return;
      ref.read(bookingDraftProvider.notifier).clear();
      context.go(AppRoutes.confirmation(booking.id));
    } on Object catch (e, st) {
      AppLogger.error('booking.createFailed', error: e, stackTrace: st);
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = context.formats.error(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return PopScope(
      // Prevent leaving mid-submit, which could hide the result.
      canPop: !_submitting,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.reviewBooking)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.xxl,
          ),
          children: [
            StepLabel(step: 2, total: 2, title: l10n.stepReview),
            const SizedBox(height: AppSpacing.lg),
            TripSummaryTile(
              trip: widget.trip,
              trailing: TextButton(
                onPressed: _submitting ? null : () => context.pop(),
                child: Text(l10n.edit),
              ),
            ),
            SectionHeader(
              title: l10n.yourDetails,
              padding: const EdgeInsets.only(
                top: AppSpacing.xl,
                bottom: AppSpacing.md,
              ),
            ),
            BookingDetailsCard(trip: widget.trip, request: widget.request),
            SectionHeader(
              title: l10n.priceSummary,
              padding: const EdgeInsets.only(
                top: AppSpacing.xl,
                bottom: AppSpacing.md,
              ),
            ),
            PriceSummaryCard(price: widget.request.price),
            const SizedBox(height: AppSpacing.lg),
            NoticeBanner(
              icon: Icons.science_outlined,
              message: l10n.demoBookingNotice,
            ),
            const SizedBox(height: AppSpacing.sm),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _acknowledged,
              onChanged: _submitting
                  ? null
                  : (v) => setState(() => _acknowledged = v ?? false),
              title: Text(l10n.demoAcknowledge),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ),
          ],
        ),
        bottomNavigationBar: BottomActionBar(
          child: AppButton(
            label: l10n.confirmDemoBooking,
            loadingLabel: l10n.savingBooking,
            loading: _submitting,
            expand: true,
            onPressed: _acknowledged ? _confirm : null,
          ),
        ),
      ),
    );
  }
}
