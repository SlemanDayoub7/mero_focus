import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_spacing.dart';
import '../../theme/report_palette.dart';

class ReportCard extends StatelessWidget {
  const ReportCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.rc.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.rc.border),
      ),
      child: child,
    );
  }
}
