import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/platform/external_links.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text.dart';
import '../widgets/app_mark.dart';
import '../widgets/update_check_card.dart';
import '../widgets/version_label.dart';

const _githubIssuesUrl = 'https://github.com/SlemanDayoub7/mero_focus/issues';
const _linkedinUrl = 'https://www.linkedin.com/in/sleman-dayoub-6b95a6284/';
const _siteBaseUrl = 'https://merofocussite.vercel.app';

String _legalUrl(Locale locale, String page) {
  final languagePath = locale.languageCode == 'ar' ? '' : 'en/';
  return '$_siteBaseUrl/$languagePath$page.html';
}

/// Who makes the app, where to reach them, and the note that closes it.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  Future<void> _openLink(BuildContext context, String url) async {
    final opened = await const ExternalLinks().open(Uri.parse(url));
    if (opened || !context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.aboutLinkOpenFailed)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppScaffold(
      appBar: AppAppBar(title: l10n.aboutTitle),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: AppMark(size: 72)),
                const SizedBox(height: AppSpacing.md),
                AppText(
                  l10n.appName,
                  variant: AppTextVariant.title,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                AppText(
                  l10n.settingsDeveloperName,
                  variant: AppTextVariant.caption,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                const Center(child: VersionLabel()),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const UpdateCheckCard(),
          const SizedBox(height: AppSpacing.lg),
          AppText(l10n.settingsDeveloperLabel, variant: AppTextVariant.title),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.elevated,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    color: AppColors.paper,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        l10n.settingsDeveloperName,
                        variant: AppTextVariant.bodyStrong,
                      ),
                      const SizedBox(height: 2),
                      AppText(
                        l10n.aboutDeveloperRole,
                        variant: AppTextVariant.label,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      AppText(
                        l10n.aboutDeveloperBody,
                        variant: AppTextVariant.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppText(l10n.aboutContactTitle, variant: AppTextVariant.title),
          const SizedBox(height: AppSpacing.xs),
          AppText(l10n.aboutContactBody, variant: AppTextVariant.caption),
          const SizedBox(height: AppSpacing.sm),
          _AboutLinkCard(
            icon: Icons.feedback_outlined,
            title: l10n.aboutReportIssueTitle,
            hint: l10n.aboutReportIssueHint,
            onTap: () => _openLink(context, _githubIssuesUrl),
          ),
          const SizedBox(height: AppSpacing.sm),
          _AboutLinkCard(
            icon: Icons.work_outline,
            title: l10n.aboutLinkedInTitle,
            hint: l10n.settingsDeveloperName,
            onTap: () => _openLink(context, _linkedinUrl),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppText(l10n.aboutLegalTitle, variant: AppTextVariant.title),
          const SizedBox(height: AppSpacing.sm),
          _AboutLinkCard(
            icon: Icons.privacy_tip_outlined,
            title: l10n.aboutPrivacyTitle,
            hint: l10n.aboutPrivacyHint,
            onTap: () => _openLink(
              context,
              _legalUrl(Localizations.localeOf(context), 'privacy'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _AboutLinkCard(
            icon: Icons.description_outlined,
            title: l10n.aboutTermsTitle,
            hint: l10n.aboutTermsHint,
            onTap: () => _openLink(
              context,
              _legalUrl(Localizations.localeOf(context), 'terms'),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppText(l10n.aboutLoveTitle, variant: AppTextVariant.title),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            color: AppColors.tint(AppColors.paper, 0.08),
            borderColor: AppColors.tint(AppColors.paper, 0.3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.favorite, color: AppColors.paper, size: 24),
                const SizedBox(height: AppSpacing.sm),
                AppText(l10n.aboutLoveMessage, variant: AppTextVariant.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutLinkCard extends StatelessWidget {
  const _AboutLinkCard({
    required this.icon,
    required this.title,
    required this.hint,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.elevated,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Icon(icon, size: 22, color: AppColors.paper),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(title, variant: AppTextVariant.bodyStrong),
                const SizedBox(height: AppSpacing.xs),
                AppText(hint, variant: AppTextVariant.caption),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Icon(Icons.open_in_new, size: 18, color: AppColors.inkMuted),
        ],
      ),
    );
  }
}
