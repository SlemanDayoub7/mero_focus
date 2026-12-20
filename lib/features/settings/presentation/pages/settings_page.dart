import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/ambient_sounds.dart';
import '../../../../core/demo/demo_data_seeder.dart';
import '../../../../core/di/core_providers.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../background_overlay/presentation/widgets/background_permissions_section.dart';
import '../../../focus/presentation/providers/focus_providers.dart';
import '../controllers/settings_actions.dart';
import '../formatting/sound_labels.dart';
import '../widgets/about_section.dart';
import '../widgets/backup_section.dart';
import '../widgets/chooser_choice.dart';
import '../widgets/chooser_sheet.dart';
import '../widgets/chooser_tile.dart';
import '../widgets/demo_data_section.dart';
import '../widgets/language_toggle.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key, this.applySafeArea = true});

  /// Tab hosts already inset their content, so a second bottom inset would
  /// waste space above the navigation bar.
  final bool applySafeArea;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currentLocale = ref.watch(localeProvider);
    final isDev = ref.watch(appEnvironmentProvider).isDev;
    final prefs = ref.watch(plannerPreferencesProvider).value;

    Future<void> runAction(Future<void> Function() action) async {
      try {
        await action();
      } catch (_) {
        if (!context.mounted) return;
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
      }
    }

    Future<void> selectSound(String? id) async {
      if (prefs == null) return;
      await ref.read(settingsActionsProvider).selectSound(prefs, id);
    }

    Future<void> generateDemoData() async {
      final generated = await ref.read(demoDataSeederProvider).seed();
      if (!context.mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(generated ? l10n.demoDataDone : l10n.demoDataAlready),
        ),
      );
    }

    return AppScaffold(
      applySafeArea: applySafeArea,
      appBar: AppAppBar(title: l10n.settings),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AboutSection(onOpenAbout: () => AppRouter.toAbout(context)),
          const SizedBox(height: AppSpacing.xl),

          AppText(
            l10n.settingsPreferencesSection,
            variant: AppTextVariant.title,
          ),
          const SizedBox(height: AppSpacing.sm),
          LanguageToggle(
            icon: Icons.translate,
            label: l10n.languageSection,
            arabicLabel: l10n.languageArabicNative,
            englishLabel: l10n.languageEnglishNative,
            isArabic: currentLocale.languageCode == 'ar',
            onSelectArabic: () => unawaited(
              ref.read(localeProvider.notifier).setLocale(const Locale('ar')),
            ),
            onSelectEnglish: () => unawaited(
              ref.read(localeProvider.notifier).setLocale(const Locale('en')),
            ),
          ),
          if (AmbientSounds.enabled) ...[
            const SizedBox(height: AppSpacing.sm),
            ChooserTile(
              icon: Icons.graphic_eq_outlined,
              label: l10n.settingsSoundSection,
              value: soundLabel(context, prefs?.whiteNoiseSoundId),
              onTap: () => showChooserSheet(
                context: context,
                title: l10n.settingsSoundSection,
                choices: [
                  ChooserChoice(
                    label: l10n.soundNone,
                    selected: prefs?.whiteNoiseSoundId == null,
                    onSelected: () =>
                        unawaited(runAction(() => selectSound(null))),
                  ),
                  for (final id in AmbientSounds.all)
                    ChooserChoice(
                      label: soundLabel(context, id),
                      selected: prefs?.whiteNoiseSoundId == id,
                      onSelected: () =>
                          unawaited(runAction(() => selectSound(id))),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),

          AppText(l10n.settingsBackupSection, variant: AppTextVariant.title),
          const SizedBox(height: AppSpacing.sm),
          const BackupSection(),
          const SizedBox(height: AppSpacing.xl),

          AppText(l10n.backgroundPermissions, variant: AppTextVariant.title),
          const SizedBox(height: AppSpacing.sm),
          const BackgroundPermissionsSection(),
          if (isDev) ...[
            const SizedBox(height: AppSpacing.xl),
            DemoDataSection(
              onGenerate: () => unawaited(runAction(generateDemoData)),
            ),
          ],
        ],
      ),
    );
  }
}
