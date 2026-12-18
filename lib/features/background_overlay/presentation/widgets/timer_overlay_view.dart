import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/overlay_timer_data.dart';

/// Floating timer chip: phase, linked task, the countdown and a progress mark.
///
/// This isolate runs without the app Theme, so every colour comes from
/// [AppColors] and every size from the shared spacing/typography scales. The
/// window itself is transparent; only the solid, lightly frosted card paints,
/// so the chip reads as a premium panel over any app.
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
    final taskTitle = data?.taskTitle.trim() ?? '';

    // A floating chip has a fixed size, so the user's text scale is clamped
    // instead of letting long text push the card out of its window.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm - 2),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  AppColors.elevated.withValues(alpha: 0.94),
                  AppColors.card.withValues(alpha: 0.88),
                ],
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: AppColors.outline.withValues(alpha: 0.45),
                width: 1,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.canvas.withValues(alpha: 0.55),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: SizedBox.expand(
              child: InkWell(
                onTap: () => FlutterOverlayWindow.openApp(),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: AppSpacing.md - 4,
                          end: AppSpacing.xs,
                          top: AppSpacing.sm,
                          bottom: AppSpacing.sm,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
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
                            if (taskTitle.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                taskTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodyStrong.copyWith(
                                  color: AppColors.ink,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                            const SizedBox(height: 3),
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
                                  fontFeatures: const <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    l10n.overlayOpenLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.label.copyWith(
                                      color: AppColors.inkMuted,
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
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.paper,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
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
