import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/core_providers.dart';
import '../../../app/localization/l10n.dart';
import '../../../app/router/app_router.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../shared/widgets/common.dart';
import '../../bookings/presentation/bookings_providers.dart';
import '../../favorites/presentation/favorites_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../domain/app_settings.dart';
import 'settings_providers.dart';

/// App version shown in Settings and About.
const appVersion = '1.0.0';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_outline),
        title: Text(l10n.resetDialogTitle),
        content: Text(l10n.resetDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.reset),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (ref.read(appConfigProvider).useMockData) {
      await ref.read(bookingsProvider.notifier).clear();
      await ref.read(profileProvider.notifier).clear();
    }
    await ref.read(favoritesProvider.notifier).clear();
    await ref.read(settingsProvider.notifier).reset();
    ref.read(bookingDraftProvider.notifier).clear();
    messenger.showSnackBar(SnackBar(content: Text(l10n.dataReset)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          children: [
            SectionHeader(title: l10n.appearance),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: SegmentedButton<AppThemePreference>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: AppThemePreference.system,
                    label: Text(l10n.themeSystem),
                    icon: const Icon(Icons.brightness_auto_outlined),
                  ),
                  ButtonSegment(
                    value: AppThemePreference.light,
                    label: Text(l10n.themeLight),
                    icon: const Icon(Icons.light_mode_outlined),
                  ),
                  ButtonSegment(
                    value: AppThemePreference.dark,
                    label: Text(l10n.themeDark),
                    icon: const Icon(Icons.dark_mode_outlined),
                  ),
                ],
                selected: {settings.theme},
                onSelectionChanged: (s) => notifier.setTheme(s.first),
              ),
            ),
            SectionHeader(title: l10n.language),
            SettingsGroup(
              children: [
                for (final (language, label) in [
                  (AppLanguage.system, l10n.languageSystem),
                  (AppLanguage.english, 'English'),
                  (AppLanguage.khmer, 'ភាសាខ្មែរ'),
                ])
                  ListTile(
                    title: Text(label),
                    trailing: settings.language == language
                        ? Icon(Icons.check, color: scheme.primary)
                        : null,
                    selected: settings.language == language,
                    onTap: () => notifier.setLanguage(language),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.sm,
                AppSpacing.page,
                0,
              ),
              child: Text(
                l10n.contentLanguageNote,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
            SectionHeader(title: l10n.aboutSection),
            SettingsGroup(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.aboutAndCredits),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.about),
                ),
                ListTile(
                  leading: Icon(Icons.delete_outline, color: scheme.error),
                  title: Text(
                    l10n.resetData,
                    style: TextStyle(color: scheme.error),
                  ),
                  onTap: () => _confirmReset(context, ref),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              l10n.versionFooter(appVersion),
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
