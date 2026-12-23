import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text.dart';

/// Second line of a task card: the joined meta text (estimate, due date).
class TaskMetaRow extends StatelessWidget {
  const TaskMetaRow({super.key, required this.meta});

  final String meta;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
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
