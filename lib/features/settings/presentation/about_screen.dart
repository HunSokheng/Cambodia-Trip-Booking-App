import 'package:material_ui/material_ui.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../shared/widgets/common.dart';
import '../data/photo_credits.dart';
import 'settings_screen.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            Text(l10n.appTitle, style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.aboutBody, style: theme.textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.lg),
            NoticeBanner(
              icon: Icons.science_outlined,
              message: l10n.prototypeNotice,
            ),
            SectionHeader(
              title: l10n.photoCredits,
              padding: const EdgeInsets.only(
                top: AppSpacing.xl,
                bottom: AppSpacing.sm,
              ),
            ),
            Text(l10n.photoCreditsBody, style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            for (final c in photoCredits)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.subject, style: theme.textTheme.titleSmall),
                    Text(
                      '${c.author} · ${c.license}',
                      style: theme.textTheme.bodySmall,
                    ),
                    SelectableText(
                      c.source,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            TextButton(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: l10n.appTitle,
                applicationVersion: appVersion,
              ),
              child: Text(l10n.openSourceLicences),
            ),
          ],
        ),
      ),
    );
  }
}
