import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/core_providers.dart';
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

/// Final step of the local-only demo checkout. It never collects payment data.
class BookingPaymentScreen extends ConsumerWidget {
  const BookingPaymentScreen({required this.tripId, super.key});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(appConfigProvider).useMockData) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(context.l10n.bookingNotFound)),
      );
    }
    final draft = ref.watch(bookingDraftProvider);
    return AsyncValueView(
      value: ref.watch(tripProvider(tripId)),
      standalone: true,
      onRetry: () => ref.invalidate(catalogProvider),
      data: (trip) {
        if (trip == null || draft == null || draft.tripId != tripId) {
          return Scaffold(
            appBar: AppBar(),
            body: MessageView(
              icon: Icons.payment_outlined,
              title: context.l10n.tripNotAvailable,
              message: context.l10n.tripNotAvailableBody,
            ),
          );
        }
        return _DemoPayment(trip: trip, request: draft);
      },
    );
  }
}

class _DemoPayment extends ConsumerStatefulWidget {
  const _DemoPayment({required this.trip, required this.request});

  final Trip trip;
  final BookingRequest request;

  @override
  ConsumerState<_DemoPayment> createState() => _DemoPaymentState();
}

class _DemoPaymentState extends ConsumerState<_DemoPayment> {
  late DemoPaymentMethod _selected =
      widget.request.paymentMethod ?? DemoPaymentMethod.card;
  bool _submitting = false;
  String? _error;

  void _select(DemoPaymentMethod method) {
    setState(() => _selected = method);
    ref
        .read(bookingDraftProvider.notifier)
        .set(widget.request.copyWith(paymentMethod: method));
  }

  Future<void> _confirm() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final request = widget.request.copyWith(paymentMethod: _selected);
    ref.read(bookingDraftProvider.notifier).set(request);
    try {
      final booking = await ref
          .read(bookingsProvider.notifier)
          .create(widget.trip, request);
      if (!mounted) return;
      ref.read(bookingDraftProvider.notifier).clear();
      context.go(AppRoutes.confirmation(booking.id));
    } on Object catch (error, stackTrace) {
      AppLogger.error(
        'booking.createFailed',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = context.formats.error(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return PopScope(
      canPop: !_submitting,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.paymentTitle)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.xxl,
          ),
          children: [
            StepLabel(step: 3, total: 3, title: l10n.paymentTitle),
            const SizedBox(height: AppSpacing.lg),
            TripSummaryTile(trip: widget.trip),
            SectionHeader(
              title: l10n.paymentMethod,
              padding: const EdgeInsets.only(
                top: AppSpacing.xl,
                bottom: AppSpacing.sm,
              ),
            ),
            Text(
              l10n.paymentIntro,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final method in DemoPaymentMethod.values) ...[
              _PaymentMethodTile(
                method: method,
                selected: _selected == method,
                onSelected: () => _select(method),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            const SizedBox(height: AppSpacing.sm),
            NoticeBanner(
              icon: Icons.info_outline,
              message: l10n.paymentDemoNotice,
            ),
            SectionHeader(
              title: l10n.priceSummary,
              padding: const EdgeInsets.only(
                top: AppSpacing.xl,
                bottom: AppSpacing.md,
              ),
            ),
            PriceSummaryCard(price: widget.request.price),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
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
            icon: Icons.check_circle_outline,
            loadingLabel: l10n.savingBooking,
            loading: _submitting,
            expand: true,
            onPressed: _confirm,
          ),
        ),
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  const _PaymentMethodTile({
    required this.method,
    required this.selected,
    required this.onSelected,
  });

  final DemoPaymentMethod method;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final title = _title(context, method);
    return Semantics(
      button: true,
      selected: selected,
      label: '$title. ${context.l10n.demoOnlyLabel}',
      onTap: onSelected,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer.withValues(alpha: 0.35)
                : scheme.surfaceContainerLow,
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 1.5 : 1,
            ),
            borderRadius: AppRadius.card,
          ),
          child: InkWell(
            onTap: onSelected,
            borderRadius: AppRadius.card,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: scheme.secondaryContainer,
                    foregroundColor: scheme.onSecondaryContainer,
                    child: Icon(_icon(method)),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleSmall),
                        const SizedBox(height: 2),
                        Text(
                          context.l10n.demoOnlyLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _title(BuildContext context, DemoPaymentMethod method) {
    final l10n = context.l10n;
    return switch (method) {
      DemoPaymentMethod.card => l10n.paymentCard,
      DemoPaymentMethod.abaPay => l10n.paymentAbaPay,
      DemoPaymentMethod.wingPay => l10n.paymentWingPay,
      DemoPaymentMethod.cashOnPickup => l10n.paymentCashPickup,
    };
  }

  static IconData _icon(DemoPaymentMethod method) => switch (method) {
    DemoPaymentMethod.card => Icons.credit_card_outlined,
    DemoPaymentMethod.abaPay => Icons.account_balance_wallet_outlined,
    DemoPaymentMethod.wingPay => Icons.wallet_outlined,
    DemoPaymentMethod.cashOnPickup => Icons.payments_outlined,
  };
}
