import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/collage/paper_progress.dart';
import '../../../../focus/domain/models/achievement_track.dart';
import '../../formatting/report_texts.dart';
import '../../theme/report_palette.dart';

/// One achievement track: icon, current value, every tier (reached ones lit),
/// progress to the next tier and the top tier that can be reached.
class AchievementTrackRow extends StatelessWidget {
  const AchievementTrackRow({
    super.key,
    required this.track,
    required this.icon,
  });

  final AchievementTrack track;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final value = track.id == AchievementTrackId.hours
        ? track.current.toDouble().toStringAsFixed(1)
        : '${track.current.floor()}';
    final next = track.nextTier;
    final color = track.completed ? context.rc.success : context.rc.accent;
    final muted = AppTypography.caption.copyWith(
      color: context.rc.textMuted,
      fontSize: 11,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(AppSpacing.radiusPaper),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ReportTexts.trackTitle(context, track.id),
                      style: AppTypography.body.copyWith(
                        color: context.rc.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    ReportTexts.trackValue(context, track.id, value),
                    style: muted,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TornProgressBar(
                progress: track.progressToNext,
                color: color,
                track: context.rc.cardElevated,
                height: 6,
                seed: 41 + track.id.index,
              ),
              const SizedBox(height: 8),
              // Every level, so the user sees where they can get to.
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (var i = 0; i < track.tiers.length; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: i < track.reachedCount
                            ? color.withValues(alpha: 0.2)
                            : context.rc.cardElevated,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: i < track.reachedCount
                              ? color
                              : context.rc.border,
                        ),
                      ),
                      child: Text(
                        '${track.tiers[i]}',
                        style: muted.copyWith(
                          color: i < track.reachedCount
                              ? context.rc.text
                              : context.rc.textMuted,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                next == null
                    ? context.l10n.reportsCompleted
                    : context.l10n.reportsNextTier(
                        ReportTexts.trackValue(context, track.id, '$next'),
                      ),
                style: muted,
              ),
              Text(
                context.l10n.reportsTopLevel(
                  ReportTexts.trackValue(
                    context,
                    track.id,
                    '${track.tiers.last}',
                  ),
                ),
                style: muted,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
