import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../focus/domain/entities/subject.dart';
import '../theme/subject_palette.dart';

/// Second line of a task card: a subject colour dot followed by the joined
/// meta text (subject, estimate, due date).
class TaskMetaRow extends StatelessWidget {
  const TaskMetaRow({super.key, required this.meta, this.subject});

  final String meta;
  final Subject? subject;

  @override
  Widget build(BuildContext context) {
    final subject = this.subject;
    return Row(
      children: [
        if (subject != null) ...[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: SubjectPalette.fromHex(subject.colorHex),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
        ],
        Expanded(
          child: AppText(
            meta,
            variant: AppTextVariant.caption,
            color: AppColors.inkMuted,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
