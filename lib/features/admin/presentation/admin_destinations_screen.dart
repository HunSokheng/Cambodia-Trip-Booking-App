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

class AdminDestinationsScreen extends ConsumerStatefulWidget {
  const AdminDestinationsScreen({super.key});

  @override
  ConsumerState<AdminDestinationsScreen> createState() =>
      _AdminDestinationsScreenState();
}

class _AdminDestinationsScreenState
    extends ConsumerState<AdminDestinationsScreen> {
  bool _saving = false;

  Future<void> _edit(Json? row) async {
    final draft = await showDialog<AdminCatalogDraft>(
      context: context,
      builder: (_) => DestinationAdminForm(initial: row),
    );
    if (draft == null || !mounted) return;
    setState(() => _saving = true);
    try {
      await saveAdminDestination(
        ref.read(dioProvider),
        id: draft.id,
        data: draft.data,
      );
      if (!mounted) return;
      ref.invalidate(adminDestinationsProvider);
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
      await deleteAdminDestination(
        ref.read(dioProvider),
        row['id'] as String,
      );
      if (!mounted) return;
      ref.invalidate(adminDestinationsProvider);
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
        title: Text(l10n.adminDestinations),
        actions: [
          IconButton(
            tooltip: l10n.retry,
            onPressed: () => ref.invalidate(adminDestinationsProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: role.value == 'owner' || role.value == 'admin'
          ? FloatingActionButton.extended(
              onPressed: _saving ? null : () => _edit(null),
              icon: const Icon(Icons.add),
              label: Text(l10n.adminAddDestination),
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
          return destinations.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(
              child: FilledButton(
                onPressed: () => ref.invalidate(adminDestinationsProvider),
                child: Text(l10n.retry),
              ),
            ),
            data: (rows) => ContentWidth(
              child: Stack(
                children: [
                  RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(adminDestinationsProvider);
                      await ref.read(adminDestinationsProvider.future);
                    },
                    child: rows.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: 100),
                              Center(child: Text(l10n.adminNoDestinations)),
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
                              final published = row['is_published'] == true;
                              final subtitle = [
                                row['province']?.toString() ?? '',
                                row['category']?.toString() ?? '',
                                published
                                    ? l10n.adminPublished
                                    : l10n.adminUnpublished,
                              ].where((value) => value.isNotEmpty).join(' · ');
                              return Card(
                                child: ListTile(
                                  title: Text(row['name']?.toString() ?? ''),
                                  subtitle: Text(subtitle),
                                  leading: Icon(
                                    published
                                        ? Icons.public_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  trailing: Wrap(
                                    spacing: AppSpacing.xs,
                                    children: [
                                      IconButton(
                                        tooltip: l10n.edit,
                                        onPressed: _saving ? null : () => _edit(row),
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
          );
        },
      ),
    );
  }
}
