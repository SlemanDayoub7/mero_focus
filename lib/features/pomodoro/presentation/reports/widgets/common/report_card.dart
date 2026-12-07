import 'package:flutter/material.dart';

import '../../../../../../core/widgets/app_card.dart';

/// Reports and the planner share one card shape. Kept as a named wrapper so
/// the reports section reads as its own component while the geometry stays
/// identical everywhere.
class ReportCard extends StatelessWidget {
  const ReportCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AppCard(child: child);
}
