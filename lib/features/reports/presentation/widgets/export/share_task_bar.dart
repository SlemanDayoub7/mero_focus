import 'package:flutter/material.dart';

import '../../../../../core/formatting/duration_labels.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';

/// One top-task row on the shareable image: name, duration and a bar relative
/// to the busiest task.
class ShareTaskBar extends StatelessWidget {
  const ShareTaskBar({
    super.key,
    required this.name,
    required this.seconds,
    required this.fraction,
  });

  final String name;
  final int seconds;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final c = context.rc;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body.copyWith(
                    color: c.text,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
              Text(
                Duration(seconds: seconds).labelOf(context),
                style: AppTypography.caption.copyWith(
                  color: c.textMuted,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: fraction.clamp(0.0, 1.0),
              minHeight: 5,
              color: c.accent,
              backgroundColor: c.cardElevated,
            ),
          ),
        ],
      ),
    );
  }
}
