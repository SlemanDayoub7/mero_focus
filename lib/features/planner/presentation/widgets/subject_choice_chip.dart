import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../focus/domain/entities/subject.dart';
import '../theme/subject_palette.dart';

/// Subject chip with a checkmark for selection, so the choice is not carried
/// by a tint alone. Uses the accessible primary container pair for selected
/// ink instead of an alpha-blended subject colour.
class SubjectChoiceChip extends StatelessWidget {
  const SubjectChoiceChip({
    super.key,
    required this.subject,
    required this.selected,
    required this.onSelected,
  });

  final Subject subject;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      avatar: selected
          ? Icon(
              Icons.check,
              size: 16,
              color: context.colors.onPrimaryContainer,
            )
          : Icon(
              Icons.circle,
              size: 12,
              color: SubjectPalette.fromHex(subject.colorHex),
            ),
      label: Text(subject.name),
      selected: selected,
      showCheckmark: false,
      onSelected: onSelected,
    );
  }
}
