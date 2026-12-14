import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/collage/paper_surface.dart';
import '../../../../focus/domain/models/achievement_track.dart';
import '../../theme/report_palette.dart';
import '../common/info_button.dart';
import '../common/report_card.dart';
import 'achievement_track_row.dart';

/// Tiered achievements. Each row shows the current value, every level with the
/// reached ones lit, the progress to the next level and the top level you can
/// reach. The (i) button explains how achievements work.
class AchievementTracksCard extends StatelessWidget {
  const AchievementTracksCard({super.key, required this.tracks});

  final List<AchievementTrack> tracks;

  static IconData _icon(AchievementTrackId id) => switch (id) {
    AchievementTrackId.hours => Icons.schedule,
    AchievementTrackId.sessions => Icons.repeat,
    AchievementTrackId.streak => Icons.local_fire_department,
    AchievementTrackId.goalStreak => Icons.flag,
    AchievementTrackId.deepSession => Icons.self_improvement,
  };

  int _top(AchievementTrackId id) =>
      tracks.firstWhere((t) => t.id == id).tiers.last;

  @override
  Widget build(BuildContext context) {
    return ReportCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.reportsTabAchievements,
                  style: AppTypography.title.copyWith(color: context.rc.text),
                ),
              ),
              InfoButton(
                title: context.l10n.reportsAchievementsInfoTitle,
                body: context.l10n.reportsAchievementsInfoBody(
                  _top(AchievementTrackId.hours),
                  _top(AchievementTrackId.sessions),
                  _top(AchievementTrackId.streak),
                  _top(AchievementTrackId.goalStreak),
                  _top(AchievementTrackId.deepSession),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < tracks.length; i++) ...[
            AchievementTrackRow(track: tracks[i], icon: _icon(tracks[i].id)),
            if (i != tracks.length - 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: PaperDivider(color: context.rc.border),
              ),
          ],
        ],
      ),
    );
  }
}
