import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/session.dart';
import '../../../core/providers/core_providers.dart';
import '../../../app/router/app_router.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../shared/providers/catalog_providers.dart';
import '../../../shared/widgets/common.dart';
import '../../bookings/presentation/bookings_providers.dart';
import '../../admin/data/admin_providers.dart';
import '../../favorites/presentation/favorites_providers.dart';
import '../domain/user_profile.dart';
import 'profile_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final accountRole = ref.watch(currentUserRoleProvider);
    final profile = ref.watch(profileProvider).value ?? const UserProfile();
    final groups = ref.watch(bookingGroupsProvider).value;
    final upcoming = groups?.upcoming ?? const [];
    final savedCount = ref.watch(favoritesProvider).value?.length ?? 0;
    final catalog = ref.watch(catalogProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        actions: [
          if (!ref.watch(appConfigProvider).useMockData)
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout),
              onPressed: ref.read(signedInProvider.notifier).logout,
            ),
        ],
      ),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          children: [
            _ProfileHeader(
              name: profile.fullName.isEmpty
                  ? l10n.travellerDefaultName
                  : profile.fullName,
              initials: profile.fullName.isEmpty ? null : profile.initials,
              subtitle: profile.email.isEmpty
                  ? l10n.addDetailsPrompt
                  : profile.email,
              onEdit: () => context.push(AppRoutes.editProfile),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: Row(
                children: [
                  _Stat(
                    value: upcoming.length,
                    label: l10n.statUpcoming,
                    onTap: () => context.go(AppRoutes.bookings),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _Stat(
                    value: groups?.past.length ?? 0,
                    label: l10n.statTripsTaken,
                    onTap: () => context.go(AppRoutes.bookings),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _Stat(
                    value: savedCount,
                    label: l10n.statSaved,
                    onTap: () => context.push(AppRoutes.saved),
                  ),
                ],
              ),
            ),
            if (upcoming.isNotEmpty) ...[
              SectionHeader(title: l10n.nextTrip),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page,
                ),
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.flight_takeoff),
                    title: Text(
                      catalog?.trip(upcoming.first.tripId)?.title ??
                          l10n.upcomingTrip,
                    ),
                    subtitle: Text(
                      context.formats.date(upcoming.first.departureDate),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        context.push(AppRoutes.booking(upcoming.first.id)),
                  ),
                ),
              ),
            ],
            SectionHeader(title: l10n.accountSection),
            SettingsGroup(
              children: [
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: Text(l10n.personalDetails),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.editProfile),
                ),
                ListTile(
                  leading: const Icon(Icons.favorite_border),
                  title: Text(l10n.savedDestinations),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.saved),
                ),
                ListTile(
                  leading: const Icon(Icons.history),
                  title: Text(l10n.bookingHistory),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go(AppRoutes.bookings),
                ),
                if (accountRole.value == 'owner' || accountRole.value == 'admin')
                  ListTile(
                    leading: const Icon(Icons.admin_panel_settings_outlined),
                    title: Text(l10n.adminDashboardTitle),
                    subtitle: Text(accountRole.value!.toUpperCase()),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.admin),
                  ),
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: Text(l10n.settings),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.settings),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.name,
    required this.initials,
    required this.subtitle,
    required this.onEdit,
  });

  final String name;
  final String? initials;
  final String subtitle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.xl,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: scheme.primaryContainer,
            foregroundColor: scheme.onPrimaryContainer,
            child: initials == null
                ? const Icon(Icons.person_outline, size: 32)
                : Text(initials!, style: theme.textTheme.headlineSmall),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.titleLarge),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            tooltip: context.l10n.editProfile,
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.onTap});

  final int value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Semantics(
              button: true,
              label: '$value $label',
              child: ExcludeSemantics(
                child: Column(
                  children: [
                    Text(
                      '$value',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium,
                    ),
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
