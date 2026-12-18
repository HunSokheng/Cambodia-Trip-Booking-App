import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/network/live_api.dart';
import '../../../core/providers/core_providers.dart';
import '../../../shared/widgets/common.dart';
import '../data/admin_providers.dart';
import 'admin_catalog_forms.dart';

class AdminTripsScreen extends ConsumerStatefulWidget {
  const AdminTripsScreen({super.key});

  @override
  ConsumerState<AdminTripsScreen> createState() => _AdminTripsScreenState();
}

class _AdminTripsScreenState extends ConsumerState<AdminTripsScreen> {
  bool _saving = false;

  Future<void> _edit(Json? row, List<Json> destinations) async {
    if (destinations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.adminNoDestinationAvailable)),
      );
      return;
    }
    final draft = await showDialog<AdminCatalogDraft>(
      context: context,
      builder: (_) => TripAdminForm(initial: row, destinations: destinations),
    );
    if (draft == null || !mounted) return;
    setState(() => _saving = true);
    try {
      await saveAdminTrip(
        ref.read(dioProvider),
        id: draft.id,
        data: draft.data,
      );
      if (!mounted) return;
      ref.invalidate(adminTripsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.adminCatalogSaved)),
      );
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.errorServer)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _create() async {
    try {
      final destinations = await ref.read(adminDestinationsProvider.future);
      if (!mounted) return;
      await _edit(null, destinations);
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.errorServer)),
      );
    }
  }

  Future<void> _delete(Json row) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.adminDelete),
        content: Text(l10n.adminDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.adminDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await deleteAdminTrip(ref.read(dioProvider), row['id'] as String);
      if (!mounted) return;
      ref.invalidate(adminTripsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminCatalogDeleted)),
      );
    } on DioException catch (error) {
      if (!mounted) return;
      final message = error.response?.statusCode == 409
          ? l10n.adminDeleteBlocked
          : l10n.errorServer;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorServer)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final role = ref.watch(currentUserRoleProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminTrips),
        actions: [
          IconButton(
            tooltip: l10n.retry,
            onPressed: () {
              ref.invalidate(adminTripsProvider);
              ref.invalidate(adminDestinationsProvider);
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: role.value == 'owner' || role.value == 'admin'
          ? FloatingActionButton.extended(
              onPressed: _saving ? null : _create,
              icon: const Icon(Icons.add),
              label: Text(l10n.adminAddTrip),
            )
          : null,
      body: role.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.errorNetwork)),
        data: (value) {
          if (value != 'owner' && value != 'admin') {
            return Center(child: Text(l10n.adminAccessDenied));
          }
          final destinations = ref.watch(adminDestinationsProvider);
          final trips = ref.watch(adminTripsProvider);
          return destinations.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(child: Text(l10n.adminLoadFailed)),
            data: (destinationRows) => trips.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(
                child: FilledButton(
                  onPressed: () => ref.invalidate(adminTripsProvider),
                  child: Text(l10n.retry),
                ),
              ),
              data: (rows) => ContentWidth(
                child: Stack(
                  children: [
                    RefreshIndicator(
                      onRefresh: () async {
                        ref.invalidate(adminTripsProvider);
                        ref.invalidate(adminDestinationsProvider);
                        await Future.wait([
                          ref.read(adminTripsProvider.future),
                          ref.read(adminDestinationsProvider.future),
                        ]);
                      },
                      child: rows.isEmpty
                          ? ListView(
                              children: [
                                const SizedBox(height: 100),
                                Center(child: Text(l10n.adminNoTrips)),
                              ],
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.page,
                                AppSpacing.md,
                                AppSpacing.page,
                                100,
                              ),
                              itemCount: rows.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: AppSpacing.sm),
                              itemBuilder: (context, index) {
                                final row = rows[index];
                                final destination = row['destinations'];
                                final destinationName =
                                    destination is Map<String, dynamic>
                                    ? destination['name']?.toString() ?? ''
                                    : row['destination_id']?.toString() ?? '';
                                final currency = row['currency']?.toString() ?? 'USD';
                                final price = row['price_per_person'];
                                final priceLabel = price is num
                                    ? currency + ' ' + price.toStringAsFixed(2)
                                    : '—';
                                final status = row['status']?.toString() ?? 'draft';
                                final subtitle = [
                                  destinationName,
                                  priceLabel,
                                  status.toUpperCase(),
                                ].where((value) => value.isNotEmpty).join(' · ');
                                return Card(
                                  child: ListTile(
                                    title: Text(row['title']?.toString() ?? ''),
                                    subtitle: Text(subtitle),
                                    leading: Icon(
                                      status == 'published'
                                          ? Icons.public_outlined
                                          : Icons.drafts_outlined,
                                    ),
                                    trailing: Wrap(
                                      spacing: AppSpacing.xs,
                                      children: [
                                        IconButton(
                                          tooltip: l10n.edit,
                                          onPressed: _saving
                                              ? null
                                              : () => _edit(row, destinationRows),
                                          icon: const Icon(Icons.edit_outlined),
                                        ),
                                        IconButton(
                                          tooltip: l10n.adminDelete,
                                          onPressed: _saving ? null : () => _delete(row),
                                          icon: const Icon(Icons.delete_outline),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    if (_saving)
                      const Align(
                        alignment: Alignment.topCenter,
                        child: LinearProgressIndicator(),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
