import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import 'paper_nav_icon.dart';
import 'paper_nav_icons.dart';

/// An unselected mark, quiet on the charcoal strip.
class PaperIdleMark extends StatelessWidget {
  const PaperIdleMark({super.key, required this.mark});

  final PaperNavMark mark;

  @override
  Widget build(BuildContext context) {
    return PaperNavIcon(mark: mark, color: AppColors.inkMuted, size: 26);
  }
}
