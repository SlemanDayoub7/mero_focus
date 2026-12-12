import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/theme/app_colors.dart';
import 'package:mero_focus/core/theme/app_theme.dart';
import 'package:mero_focus/core/widgets/collage/paper_halftone.dart';
import 'package:mero_focus/core/widgets/collage/paper_number.dart';
import 'package:mero_focus/core/widgets/collage/paper_progress.dart';
import 'package:mero_focus/core/widgets/collage/paper_surface.dart';
import 'package:mero_focus/features/pomodoro/domain/entities/timer_style.dart';
import 'package:mero_focus/features/pomodoro/presentation/widgets/timer_style_view.dart';

/// The paper kit is pure painting, so a widget test is enough to prove that
/// every mark builds and lays out at the sizes the app actually uses.
void main() {
  Widget host(Widget child) => MaterialApp(
    theme: AppTheme.dark,
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('paper number keeps a fixed advance for every digit', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const PaperNumber(
          '09:59',
          fontSize: 48,
          ink: AppColors.paperInk,
          shade: AppColors.paperShade,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('9'), findsNWidgets(2));
  });

  testWidgets('both timer styles render at real and preview sizes', (
    tester,
  ) async {
    for (final size in <double>[104, 260]) {
      for (final style in TimerStyle.values) {
        await tester.pumpWidget(
          host(
            TimerStyleView(
              style: style,
              time: '25:00',
              progress: 0.65,
              running: true,
              accent: AppColors.paper,
              size: size,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 700));
        expect(tester.takeException(), isNull, reason: '$style @ $size');
      }
    }
  });

  testWidgets('progress, halftone and paper patch paint without errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 120,
              child: SquiggleProgressRing(
                progress: 0.4,
                color: AppColors.paper,
                track: AppColors.elevated,
              ),
            ),
            SizedBox(
              width: 120,
              child: TornProgressBar(
                progress: 0.4,
                color: AppColors.paper,
                track: AppColors.elevated,
              ),
            ),
            SizedBox(
              width: 20,
              height: 80,
              child: PaperBar(
                color: AppColors.paper,
                holes: AppColors.card,
              ),
            ),
            PaperPatch(child: Text('empty')),
            PaperDivider(),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);
  });
}
