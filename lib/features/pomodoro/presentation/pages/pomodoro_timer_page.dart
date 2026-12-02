import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mero_focus/core/widgets/app_text.dart';

import '../../../../core/constants/defaults.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/planner_preferences.dart';
import '../../domain/entities/session_type.dart';
import '../../domain/entities/timer_snapshot.dart';
import '../controllers/planner_providers.dart';
import '../controllers/pomodoro_timer_controller.dart';
import '../controllers/subtasks_provider.dart';
import '../controllers/timer_actions.dart';
import '../sheets/task_picker_sheet.dart';
import '../sheets/timer_settings_sheet.dart';
import '../sheets/timer_style_sheet.dart';
import '../widgets/compact_timer_controls.dart';
import '../widgets/phase_indicator.dart';
import '../widgets/pomodoro_timer_display.dart';
import 'timer_fullscreen_page.dart';

/// The Pomodoro timer screen. All state lives in `pomodoroTimerProvider`;
/// this widget only renders it and forwards user intents to the controller.
///
/// Layout: three zones with fixed positions. The timer sits in the exact
/// vertical centre; the zone above (task + phase) is anchored to the timer's
/// top edge and the zone below (actions) to its bottom edge. Because the zones
/// are `Expanded` with equal flex, nothing moves when a task is selected or
/// when the secondary button appears.
class PomodoroTimerPage extends ConsumerWidget {
  const PomodoroTimerPage({super.key});

  void _pickTask(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const TaskPickerSheet(),
    );
  }

  void _openSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const TimerSettingsSheet(),
    );
  }

  void _openStyles(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const TimerStyleSheet(),
    );
  }

  Future<void> _openFullscreen(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const TimerFullscreenPage()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(pomodoroTimerProvider);
    final controller = ref.read(pomodoroTimerProvider.notifier);
    final activeTask = ref.watch(activeTaskProvider);
    final activeSubtask = ref.watch(activeSubtaskProvider);
    final prefsAsync = ref.watch(plannerPreferencesProvider);
    final prefs = prefsAsync is AsyncData<PlannerPreferences>
        ? prefsAsync.value
        : null;
    final l10n = context.l10n;

    String labelOf(SessionType type) => switch (type) {
      SessionType.work => l10n.pomodoroWork,
      SessionType.shortBreak => l10n.pomodoroShortBreak,
      SessionType.longBreak => l10n.pomodoroLongBreak,
    };

    final phaseLabel = labelOf(snapshot.phase);
    final canEdit =
        snapshot.status == TimerStatus.idle || snapshot.isBreakOffer;

    final actions = buildTimerActions(snapshot, controller, l10n);

    final taskCard = activeTask == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Card(
              elevation: 0,
              margin: EdgeInsets.zero,
              color: context.colors.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                dense: true,
                visualDensity: VisualDensity.compact,
                leading: const Icon(Icons.task_alt, size: 20),
                title: AppText(
                  activeTask.title,
                  variant: AppTextVariant.heading,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: activeSubtask == null
                    ? null
                    : AppText(
                        activeSubtask.name,
                        variant: AppTextVariant.body,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                onTap: () => _pickTask(context),
                trailing: IconButton(
                  tooltip: l10n.actionClear,
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () =>
                      ref.read(activeTaskIdProvider.notifier).select(null),
                ),
              ),
            ),
          );

    return AppScaffold(
      transparentBackground: true,
      appBar: null,
      body: LayoutBuilder(
        builder: (context, box) {
          final width = math.min(box.maxWidth, 420.0);
          final timerSize = math.min(
            math.min(width - AppSpacing.md * 2, 320.0),
            box.maxHeight * 0.4,
          );

          return Center(
            child: SizedBox(
              width: width,
              height: box.maxHeight,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top zone: phase indicator and task card, centred with
                    // breathing room above the timer.
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AnimatedSize(
                            duration: const Duration(milliseconds: 200),
                            alignment: Alignment.topCenter,
                            child:
                                taskCard ??
                                const SizedBox(width: double.infinity),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Center(
                            child: PhaseIndicator(
                              phase: snapshot.phase,
                              completedRounds: snapshot.completedRounds,
                              phaseLabel: phaseLabel,
                              roundLabel: l10n.timerRound(
                                snapshot.completedRounds + 1,
                              ),
                              roundsBeforeLongBreak:
                                  prefs?.roundsBeforeLongBreak ??
                                  AppDefaults.roundsBeforeLongBreak,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Middle: the timer, always in the vertical centre.
                    Center(
                      child: PomodoroTimerDisplay(
                        size: timerSize,
                        snapshot: snapshot,
                        onTap: canEdit
                            ? () => unawaited(
                                editPhaseDuration(
                                  context,
                                  ref,
                                  snapshot.phase,
                                  phaseLabel,
                                ),
                              )
                            : null,
                      ),
                    ),

                    // Bottom zone: primary controls then grouped secondary
                    // actions, centred under the timer.
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CompactTimerControls(
                            primaryLabel: actions.primaryLabel,
                            primaryIcon: actions.primaryIcon,
                            onPrimary: actions.onPrimary,
                            secondaryLabel: actions.secondaryLabel,
                            onSecondary: actions.onSecondary,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _SecondaryActions(
                            onPickTask: () => _pickTask(context),
                            onStyle: () => _openStyles(context),
                            onFullscreen: () =>
                                unawaited(_openFullscreen(context)),
                            onSettings: () => _openSettings(context),
                            onPermissions: () =>
                                AppRouter.toBackgroundPermissions(context),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ),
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

/// A visually quiet, grouped glass bar for everything that is not the timer's
/// primary action. Each control keeps a 48 dp target and a localised tooltip,
/// so the icons are labelled for both sighted and screen-reader users.
class _SecondaryActions extends StatelessWidget {
  const _SecondaryActions({
    required this.onPickTask,
    required this.onStyle,
    required this.onFullscreen,
    required this.onSettings,
    required this.onPermissions,
  });

  final VoidCallback onPickTask;
  final VoidCallback onStyle;
  final VoidCallback onFullscreen;
  final VoidCallback onSettings;
  final VoidCallback onPermissions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Semantics(
      container: true,
      child: Center(
        child: Container(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l10n.taskPick,
                  icon: const Icon(Icons.add_task),
                  onPressed: onPickTask,
                ),
                IconButton(
                  tooltip: l10n.timerStyle,
                  icon: const Icon(Icons.palette_outlined),
                  onPressed: onStyle,
                ),
                IconButton(
                  tooltip: l10n.timerFullscreen,
                  icon: const Icon(Icons.fullscreen),
                  onPressed: onFullscreen,
                ),
                IconButton(
                  tooltip: l10n.timerSettings,
                  icon: const Icon(Icons.tune),
                  onPressed: onSettings,
                ),
                IconButton(
                  tooltip: l10n.backgroundPermissions,
                  icon: const Icon(Icons.settings_overscan_outlined),
                  onPressed: onPermissions,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
