import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/theme/app_colors.dart';
import 'package:mero_focus/core/theme/app_theme.dart';
import 'package:mero_focus/core/theme/app_typography.dart';
import 'package:mero_focus/core/widgets/collage/ink_stamp.dart';
import 'package:mero_focus/core/widgets/collage/paper_halftone.dart';
import 'package:mero_focus/core/widgets/collage/paper_number.dart';
import 'package:mero_focus/core/widgets/collage/paper_progress.dart';
import 'package:mero_focus/core/widgets/collage/paper_surface.dart';
import 'package:mero_focus/features/pomodoro/domain/entities/timer_style.dart';
import 'package:mero_focus/features/pomodoro/presentation/widgets/timer_style_view.dart';

/// Renders the paper identity kit with the real bundled fonts so the result can
/// be looked at as PNGs instead of guessed from code.
///
/// The file deliberately does not end in `_test.dart`: goldens are sensitive to
/// the host platform and font hinting, so they must never run as part of a
/// normal `flutter test` run. Refresh them on demand with:
///
/// ```
/// flutter test test/preview/paper_preview_golden.dart --update-goldens
/// ```
///
/// Output lands in `test/preview/goldens/`. They are review artefacts, not
/// regression tests: nothing in the app depends on them.
void main() {
  setUpAll(() async {
    await _loadFont('IBMPlexSans', <String>[
      'assets/fonts/IBMPlexSans-Regular.ttf',
      'assets/fonts/IBMPlexSans-Medium.ttf',
      'assets/fonts/IBMPlexSans-SemiBold.ttf',
      'assets/fonts/IBMPlexSans-Bold.ttf',
    ]);
    await _loadFont('IBMPlexSansArabic', <String>[
      'assets/fonts/IBMPlexSansArabic-Regular.ttf',
      'assets/fonts/IBMPlexSansArabic-Medium.ttf',
      'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
      'assets/fonts/IBMPlexSansArabic-Bold.ttf',
    ]);
  });

  Widget sheet(Widget child, {Size size = const Size(520, 640)}) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: ColoredBox(
          color: AppColors.canvas,
          child: Center(
            child: SizedBox.fromSize(size: size, child: child),
          ),
        ),
      ),
    );
  }

  testWidgets('type sheet', (tester) async {
    tester.view.physicalSize = const Size(520, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      sheet(
        Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const PaperNumber(
                '25:00',
                fontSize: 104,
                ink: AppColors.paperInk,
                shade: AppColors.paperShade,
                semanticLabel: '25:00',
              ),
              const SizedBox(height: 28),
              PaperNumber(
                '04',
                fontSize: 48,
                ink: AppColors.paper,
                shade: AppColors.underPrint(AppColors.paper, 0.62),
                semanticLabel: '4',
              ),
              const SizedBox(height: 28),
              PaperText(
                '12.5',
                style: AppTypography.display.copyWith(color: AppColors.paperInk),
                shade: AppColors.underPrint(AppColors.paper, 0.5),
              ),
              const SizedBox(height: 24),
              const PaperDivider(),
              const SizedBox(height: 20),
              PaperText(
                'تركيز عميق',
                style: AppTypography.title.copyWith(color: AppColors.ink),
                shade: AppColors.underPrint(AppColors.paper, 0.35),
                angle: -0.02,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/paper_type.png'),
    );
  });

  testWidgets('marks sheet', (tester) async {
    tester.view.physicalSize = const Size(760, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      sheet(
        size: const Size(760, 560),
        Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  SizedBox.square(
                    dimension: 132,
                    child: SquiggleProgressRing(
                      progress: 0.68,
                      color: AppColors.paper,
                      track: AppColors.elevated,
                      strokeWidth: 9,
                    ),
                  ),
                  SizedBox(width: 26),
                  SizedBox.square(
                    dimension: 132,
                    child: SquiggleProgressRing(
                      progress: 0.24,
                      color: AppColors.squiggle,
                      track: AppColors.elevated,
                      strokeWidth: 6,
                      seed: 9,
                    ),
                  ),
                  SizedBox(width: 26),
                  InkStamp(
                    color: AppColors.paper,
                    size: 96,
                    icon: Icons.local_fire_department,
                  ),
                ],
              ),
              const SizedBox(height: 30),
              const TornProgressBar(
                progress: 0.42,
                color: AppColors.paper,
                track: AppColors.elevated,
                height: 10,
              ),
              const SizedBox(height: 18),
              const TornProgressBar(
                progress: 0.78,
                color: AppColors.squiggle,
                track: AppColors.elevated,
                height: 7,
                seed: 31,
              ),
              const SizedBox(height: 30),
              SizedBox(
                height: 120,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < 7; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: SizedBox(
                          width: 26,
                          height: 28.0 + i * 13,
                          child: PaperBar(
                            color: AppColors.paper,
                            holes: AppColors.card,
                            selected: i == 5,
                            seed: i,
                          ),
                        ),
                      ),
                    const SizedBox(width: 12),
                    const SizedBox(
                      width: 26,
                      height: 120,
                      child: PaperBar(
                        color: AppColors.paper,
                        holes: AppColors.card,
                        empty: true,
                        seed: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              PaperPatch(
                child: Text(
                  'لا مهام',
                  style: AppTypography.body.copyWith(color: AppColors.ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/paper_marks.png'),
    );
  });

  for (final style in TimerStyle.values) {
    testWidgets('timer ${style.name}', (tester) async {
      tester.view.physicalSize = const Size(340, 300);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        sheet(
          size: const Size(340, 300),
          Center(
            child: TimerStyleView(
              style: style,
              time: '25:00',
              progress: 0.62,
              running: true,
              accent: AppColors.paper,
              size: 260,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 900));
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/timer_${style.name}.png'),
      );
    });
  }
}

Future<void> _loadFont(String family, List<String> assets) async {
  final loader = FontLoader(family);
  for (final asset in assets) {
    final data = await rootBundle.load(asset);
    loader.addFont(Future<ByteData>.value(data));
  }
  await loader.load();
}
