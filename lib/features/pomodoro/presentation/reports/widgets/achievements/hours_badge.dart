import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/l10n/l10n_context.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../domain/stats/focus_analytics.dart';
import '../../../../domain/stats/focus_models.dart';
import '../../formatting/report_texts.dart';
import '../../theme/report_palette.dart';
import '../../widgets/common/report_card.dart';

/// Medal for total focus hours. [compact] is a small pill that can be dropped
/// anywhere (profile, header, share image); the full version shows the current
/// medal, the progress to the next one and the whole ladder of medals.
class HoursBadge extends StatelessWidget {
  const HoursBadge({super.key, required this.hours, this.compact = false});

  final double hours;
  final bool compact;

  /// Medal color for [reached] tiers (0..7): metals first, then the theme.
  static Color tierColor(BuildContext context, int reached) {
    final c = context.rc;
    final colors = [
      c.textMuted,
      const Color(0xFFCD7F32),
      const Color(0xFFC0C0C8),
      c.warning,
      c.accentAlt,
      c.chart[5],
      c.chart[7],
      c.accent,
    ];
    return colors[reached.clamp(0, colors.length - 1)];
  }

  @override
  Widget build(BuildContext context) {
    final track = AchievementTrack(
      id: AchievementTrackId.hours,
      current: hours,
      tiers: FocusAnalytics.hourTiers,
    );
    final reached = track.reachedCount;
    final color = tierColor(context, reached);
    final tierName = reached == 0
        ? context.l10n.reportsStartJourney
        : ReportTexts.hourTierName(context, reached - 1);

    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.workspace_premium, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              reached == 0
                  ? tierName
                  : context.l10n.reportsBadgeHours(track.reachedTier ?? 0),
              style: AppTypography.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    final next = track.nextTier;
    final remaining = next == null ? 0 : math.max(0, next - hours);
    return ReportCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _Medal(color: color, size: 72),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tierName,
                      style: AppTypography.title.copyWith(color: color),
                    ),
                    Text(
                      context.l10n.reportsHoursFocusLabel(
                        hours.toStringAsFixed(1),
                      ),
                      style: AppTypography.body.copyWith(
                        color: context.rc.text,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: track.progressToNext,
                        minHeight: 6,
                        color: color,
                        backgroundColor: context.rc.cardElevated,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      next == null
                          ? context.l10n.reportsMaxMedal
                          : context.l10n.reportsNextHoursRemaining(
                              next,
                              remaining.toStringAsFixed(1),
                            ),
                      style: AppTypography.caption.copyWith(
                        color: context.rc.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            context.l10n.reportsMedals,
            style: AppTypography.caption.copyWith(color: context.rc.textMuted),
          ),
          const SizedBox(height: AppSpacing.xs),
          // The whole ladder: every medal with its hours, reached ones lit.
          Row(
            children: [
              for (var i = 0; i < track.tiers.length; i++)
                Expanded(
                  child: Column(
                    children: [
                      Icon(
                        Icons.workspace_premium,
                        size: 22,
                        color: i < reached
                            ? tierColor(context, i + 1)
                            : context.rc.border,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${track.tiers[i]}',
                        style: AppTypography.caption.copyWith(
                          fontSize: 10,
                          color: i < reached
                              ? context.rc.text
                              : context.rc.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Medal extends StatelessWidget {
  const _Medal({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: 0.9), color.withValues(alpha: 0.35)],
        ),
        border: Border.all(color: color, width: 2),
      ),
      child: Icon(
        Icons.workspace_premium,
        color: Colors.white,
        size: size * 0.55,
      ),
    );
  }
}
