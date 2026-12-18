import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/router/app_router.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/providers/core_providers.dart';
import '../../../shared/widgets/common.dart';
import '../data/admin_providers.dart';

typedef AdminBooking = Map<String, dynamic>;

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  final Set<String> _busyBookings = {};

  Future<void> _review(AdminBooking booking, bool approved) async {
    final l10n = context.l10n;
    final bookingId = booking['id'] as String? ?? '';
    if (bookingId.isEmpty || _busyBookings.contains(bookingId)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          approved ? l10n.adminApproveDialogTitle : l10n.adminRejectDialogTitle,
        ),
        content: Text(l10n.adminPaymentReviewBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.adminConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busyBookings.add(bookingId));
    try {
      await reviewAdminPayment(
        ref.read(dioProvider),
        bookingId: bookingId,
        approved: approved,
      );
      if (!mounted) return;
      ref.invalidate(adminBookingsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approved ? l10n.adminPaymentApproved : l10n.adminPaymentRejected,
          ),
        ),
      );
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorServer)),
      );
    } finally {
      if (mounted) setState(() => _busyBookings.remove(bookingId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final role = ref.watch(currentUserRoleProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminDashboardTitle),
        actions: [
          IconButton(
            tooltip: l10n.retry,
            onPressed: () {
              ref.invalidate(currentUserRoleProvider);
              ref.invalidate(adminBookingsProvider);
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: role.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.errorNetwork),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: () => ref.invalidate(currentUserRoleProvider),
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
        data: (value) {
          if (value != 'owner' && value != 'admin') {
            return Center(child: Text(l10n.adminAccessDenied));
          }
          final bookings = ref.watch(adminBookingsProvider);
          return bookings.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.adminLoadFailed),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: () => ref.invalidate(adminBookingsProvider),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            ),
            data: (rows) {
              final pending = rows
                  .where((row) => row['payment_status'] == 'pending')
                  .length;
              return ContentWidth(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(adminBookingsProvider);
                    await ref.read(adminBookingsProvider.future);
                  },
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          AppSpacing.lg,
                          AppSpacing.page,
                          AppSpacing.md,
                        ),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.verified_user_outlined),
                                    const SizedBox(width: AppSpacing.sm),
                                    Text(
                                      value.toUpperCase(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  l10n.adminDashboardSubtitle,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _Metric(
                                        label: l10n.adminBookings,
                                        value: rows.length.toString(),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: _Metric(
                                        label: l10n.adminPendingPayments,
                                        value: pending.toString(),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SectionHeader(title: l10n.adminCatalog),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                        child: Card(
                          child: ListTile(
                            leading: const Icon(Icons.place_outlined),
                            title: Text(l10n.adminDestinations),
                            subtitle: Text(l10n.adminManageDestinations),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push(AppRoutes.adminDestinations),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                        child: Card(
                          child: ListTile(
                            leading: const Icon(Icons.tour_outlined),
                            title: Text(l10n.adminTrips),
                            subtitle: Text(l10n.adminManageTrips),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push(AppRoutes.adminTrips),
                          ),
                        ),
                      ),
                      SectionHeader(title: l10n.adminBookings),
                      if (rows.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.page),
                          child: Center(
                            child: Text(l10n.adminNoBookings),
                          ),
                        )
                      else
                        for (final booking in rows)
                          _BookingCard(
                            booking: booking,
                            busy: _busyBookings.contains(
                              booking['id'] as String? ?? '',
                            ),
                            onApprove: () => _review(booking, true),
                            onReject: () => _review(booking, false),
                          ),
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.page),
                        child: NoticeBanner(
                          icon: Icons.account_balance_outlined,
                          message: l10n.adminPaymentReviewWarning,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
            Text(label, style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.busy,
    required this.onApprove,
    required this.onReject,
  });

  final AdminBooking booking;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final name = booking['contact_full_name']?.toString() ?? '—';
    final email = booking['contact_email']?.toString() ?? '';
    final date = booking['departure_date']?.toString() ?? '—';
    final paymentStatus = booking['payment_status']?.toString() ?? 'unpaid';
    final reference = booking['payment_reference']?.toString() ?? '';
    final total = booking['total_amount_snapshot'];
    final amount = total is num ? context.formats.usd(total) : '—';
    final travellers = booking['travellers']?.toString() ?? '—';
    final isPending = paymentStatus == 'pending';

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.page,
        vertical: AppSpacing.xs,
      ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Chip(label: Text(paymentStatus.toUpperCase())),
                ],
              ),
              if (email.isNotEmpty) Text(email),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(
                icon: Icons.calendar_today_outlined,
                label: l10n.adminDepartureDate,
                value: date,
              ),
              InfoRow(
                icon: Icons.group_outlined,
                label: l10n.adminTraveller,
                value: travellers,
              ),
              InfoRow(
                icon: Icons.payments_outlined,
                label: l10n.adminAmount,
                value: amount,
              ),
              if (reference.isNotEmpty)
                InfoRow(
                  icon: Icons.receipt_long_outlined,
                  label: l10n.adminPaymentReference,
                  value: reference,
                ),
              if (isPending) ...[
                const Divider(),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    FilledButton.icon(
                      onPressed: busy ? null : onApprove,
                      icon: const Icon(Icons.check),
                      label: Text(l10n.adminVerifyPayment),
                    ),
                    OutlinedButton.icon(
                      onPressed: busy ? null : onReject,
                      icon: const Icon(Icons.close),
                      label: Text(l10n.adminRejectPayment),
                    ),
                  ],
                ),
                if (busy)
                  const Padding(
                    padding: EdgeInsets.only(top: AppSpacing.sm),
                    child: LinearProgressIndicator(),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
