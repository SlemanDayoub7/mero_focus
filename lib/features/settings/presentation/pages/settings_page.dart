import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/ambient_sounds.dart';
import '../../../../core/di/core_providers.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../core/widgets/collage/paper_surface.dart';
import '../../../focus/presentation/providers/focus_providers.dart';
import '../controllers/settings_actions.dart';
import '../formatting/sound_labels.dart';
import '../widgets/choice_row.dart';
import '../widgets/chooser_choice.dart';
import '../widgets/chooser_sheet.dart';
import '../widgets/chooser_tile.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key, this.applySafeArea = true});

  /// Tab hosts already inset their content, so a second bottom inset would
  /// waste space above the navigation bar.
  final bool applySafeArea;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currentLocale = ref.watch(localeProvider);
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

    return AppScaffold(
      applySafeArea: applySafeArea,
      appBar: AppAppBar(title: l10n.settings),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppText(l10n.settingsSoundSection, variant: AppTextVariant.title),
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
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: PaperDivider(),
          ),

          AppText(l10n.languageSection, variant: AppTextVariant.title),
          const SizedBox(height: AppSpacing.sm),
          RadioGroup<Locale>(
            groupValue: currentLocale,
            onChanged: (locale) {
              if (locale != null) {
                ref.read(localeProvider.notifier).setLocale(locale);
              }
            },
            child: Column(
              children: [
                ChoiceRow<Locale>(
                  label: l10n.arabic,
                  value: const Locale('ar'),
                  selected: currentLocale.languageCode == 'ar',
                ),
                ChoiceRow<Locale>(
                  label: l10n.english,
                  value: const Locale('en'),
                  selected: currentLocale.languageCode == 'en',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
