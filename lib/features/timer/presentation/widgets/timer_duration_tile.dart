import 'package:flutter/material.dart';

import '../../../../core/formatting/duration_labels.dart';

/// One phase row in the timer settings: label on the left, formatted duration
/// on the right, tap to open the minutes picker.
class TimerDurationTile extends StatelessWidget {
  const TimerDurationTile({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final Duration value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: textTheme.bodyLarge),
      trailing: Text(value.labelOf(context), style: textTheme.titleMedium),
      onTap: onTap,
    );
  }
}
