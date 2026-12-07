import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';

class PeriodNavigatorRow extends StatelessWidget {
  const PeriodNavigatorRow({
    super.key,
    required this.title,
    required this.onPrevious,
    required this.onNext,
  });

  final String title;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: onPrevious,
          icon: Icon(Icons.arrow_back_ios_new, color: context.rc.text),
        ),
        Text(
          title,
          style: AppTypography.title.copyWith(color: context.rc.text),
        ),
        IconButton(
          onPressed: onNext,
          icon: Icon(Icons.arrow_forward_ios, color: context.rc.text),
        ),
      ],
    );
  }
}
