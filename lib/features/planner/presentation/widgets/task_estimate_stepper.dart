import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';

/// Pomodoro estimate row: label on the left, minus / value / plus on the right.
/// The value is kept in a semantics node that carries the row label so screen
/// readers do not announce a bare number.
class TaskEstimateStepper extends StatelessWidget {
  const TaskEstimateStepper({
    super.key,
    required this.value,
    required this.label,
    required this.unsetLabel,
    required this.onChanged,
  });

  final int value;
  final String label;
  final String unsetLabel;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: context.textStyles.bodyMedium)),
        IconButton(
          tooltip: label,
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: value > 0 ? () => onChanged(value - 1) : null,
        ),
        Semantics(
          label: label,
          child: Text(
            value == 0 ? unsetLabel : '$value',
            style: context.textStyles.titleMedium,
          ),
        ),
        IconButton(
          tooltip: label,
          icon: const Icon(Icons.add_circle_outline),
          onPressed: () => onChanged(value + 1),
        ),
      ],
    );
  }
}
