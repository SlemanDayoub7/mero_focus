import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../focus/domain/entities/session_type.dart';
import 'phase_indicator.dart';
import 'timer_task_slot.dart';

/// Shared timer header: the phase/round pill followed by the task slot, which
/// sits directly above the countdown in both the tab and fullscreen timer.
class TimerHeader extends StatelessWidget {
  const TimerHeader({
    super.key,
    required this.phase,
    required this.phaseLabel,
    required this.roundLabel,
    required this.onPickTask,
  });

  final SessionType phase;
  final String phaseLabel;
  final String roundLabel;
  final VoidCallback onPickTask;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: PhaseIndicator(
            phase: phase,
            phaseLabel: phaseLabel,
            roundLabel: roundLabel,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TimerTaskSlot(onPick: onPickTask),
      ],
    );
  }
}
