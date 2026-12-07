import 'package:flutter/material.dart';

class DashedLine extends StatelessWidget {
  const DashedLine({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 5.0;
        const dashSpace = 4.0;
        final count = (constraints.maxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          children: [
            for (var i = 0; i < count; i++) ...[
              Container(width: dashWidth, height: 1, color: color),
              if (i != count - 1) const SizedBox(width: dashSpace),
            ],
          ],
        );
      },
    );
  }
}
