import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../focus/domain/models/streak_info.dart';
import 'share_stat.dart';

/// Current and longest streak, shown when the streak is not the hero number.
class ShareStreakRow extends StatelessWidget {
  const ShareStreakRow({super.key, required this.streak});

  final StreakInfo streak;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: ShareStat(
            value: '${streak.current}',
            label: l10n.reportsCurrentStreak,
            icon: Icons.local_fire_department,
          ),
        ),
        Expanded(
          child: ShareStat(
            value: '${streak.longest}',
            label: l10n.reportsLongestStreak,
            icon: Icons.emoji_events_outlined,
          ),
        ),
      ],
    );
  }
}
