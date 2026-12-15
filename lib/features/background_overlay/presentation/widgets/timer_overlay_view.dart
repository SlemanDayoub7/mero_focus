import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/collage/paper_surface.dart';
import '../../domain/entities/overlay_timer_data.dart';

/// Floating overlay content: a small cut-paper chip with the time, its phase,
/// a progress mark and an obvious way out.
///
/// This isolate runs without the app Theme, so every colour comes from
/// [AppColors] and every size from the shared spacing/typography scales. The
/// window itself is transparent; only the paper chip paints, so the timer
/// reads as a printed scrap over any app.
class TimerOverlayView extends StatefulWidget {
  const TimerOverlayView({super.key});

  @override
  State<TimerOverlayView> createState() => _TimerOverlayViewState();
}

class _TimerOverlayViewState extends State<TimerOverlayView> {
  StreamSubscription<dynamic>? _subscription;
  OverlayTimerData? _data;

  @override
  void initState() {
    super.initState();
    _subscription = FlutterOverlayWindow.overlayListener.listen((event) {
      final data = OverlayTimerData.fromJson(event);
      if (data != null && mounted) setState(() => _data = data);
    });
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = _data;
    final progress = data?.progress ?? 0;

    // A floating chip has a fixed size, so the user's text scale is clamped
    // instead of letting the digits push the card out of its window.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm - 2),
          child: PaperPatch(
            color: AppColors.card,
            shadowColor: AppColors.paperShade,
            shadowOffset: AppSpacing.paperShadow,
            edge: 2.6,
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.md - 4,
              end: AppSpacing.xs,
              top: AppSpacing.sm,
              bottom: AppSpacing.sm,
            ),
            seed: 11,
            child: SizedBox.expand(
              child: InkWell(
                onTap: () => FlutterOverlayWindow.openApp(),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 44),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data?.phaseLabel ?? l10n.statusLoading,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.label.copyWith(
                              color: AppColors.inkMuted,
                              fontSize: 11,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 1),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              data?.formattedTime ?? '--:--',
                              maxLines: 1,
                              style: AppTypography.heading.copyWith(
                                fontSize: 30,
                                color: AppColors.paper,
                                height: 1.1,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.overlayOpenLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.label.copyWith(
                                    color: AppColors.inkFaint,
                                    fontSize: 9,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              SizedBox(
                                width: 48,
                                height: 3,
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  widthFactor: progress,
                                  child: Container(color: AppColors.paper),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    PositionedDirectional(
                      top: 0,
                      end: 0,
                      bottom: 0,
                      child: SizedBox(
                        width: AppSpacing.minTouchTarget,
                        height: AppSpacing.minTouchTarget,
                        child: IconButton(
                          tooltip: l10n.overlayCloseTooltip,
                          icon: const Icon(Icons.close, size: 16),
                          color: AppColors.inkMuted,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(
                            width: AppSpacing.minTouchTarget,
                            height: AppSpacing.minTouchTarget,
                          ),
                          onPressed: () => FlutterOverlayWindow.closeOverlay(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
