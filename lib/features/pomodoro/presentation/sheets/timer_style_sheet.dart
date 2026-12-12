import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mero_focus/core/di/core_providers.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/timer_style.dart';
import '../controllers/timer_style_provider.dart';
import '../widgets/timer_style_view.dart';

/// Bottom sheet to pick the timer style, with a live preview of each one.
class TimerStyleSheet extends ConsumerWidget {
  const TimerStyleSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final selected = ref.watch(timerStyleProvider);
    final accent = ref.watch(primaryAccentProvider).color;

    String labelOf(TimerStyle s) => switch (s) {
      TimerStyle.arc => l10n.timerStyleArc,
      TimerStyle.bar => l10n.timerStyleBar,
    };

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.timerStyle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 0.95,
              children: [
                for (final s in TimerStyle.values)
                  _StyleCard(
                    label: labelOf(s),
                    style: s,
                    accent: accent,
                    selected: s == selected,
                    onTap: () {
                      unawaited(
                        ref.read(timerStyleProvider.notifier).select(s),
                      );
                      Navigator.of(context).pop();
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StyleCard extends StatelessWidget {
  const _StyleCard({
    required this.label,
    required this.style,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final TimerStyle style;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: ExcludeSemantics(
        child: Material(
          color: scheme.surfaceContainerLow,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPaper),
            side: BorderSide(
              color: selected ? accent : Colors.transparent,
              width: 2,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TimerStyleView(
                  style: style,
                  time: '25:00',
                  progress: 0.65,
                  running: true,
                  accent: accent,
                  size: 104,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(label, style: Theme.of(context).textTheme.labelLarge),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
