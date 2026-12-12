import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/overlay_timer_data.dart';

/// Floating overlay content: the time, its phase and an obvious way out.
///
/// This isolate runs without the app Theme, so every colour is taken from
/// [AppColors] and every size from the shared spacing/typography scales. The
/// window itself is transparent (the plugin sets a transparent view); only the
/// card paints, so the timer reads as a small paper chip over any app.
///
/// A tap anywhere on the chip (except the close target) brings Mero Focus back
/// to the front, matching what people expect from a floating widget.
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

    // A floating chip has a fixed size, so the user's text scale is clamped
    // instead of letting the digits push the card out of its window.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Material(
            color: AppColors.card,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              side: const BorderSide(color: AppColors.border),
            ),
            child: InkWell(
              onTap: () => FlutterOverlayWindow.openApp(),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 16,
                      end: 34,
                      top: 10,
                      bottom: 10,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data?.phaseLabel ?? l10n.statusLoading,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.label.copyWith(
                            color: AppColors.paper,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            data?.formattedTime ?? '--:--',
                            maxLines: 1,
                            style: AppTypography.heading.copyWith(
                              fontSize: 30,
                              color: AppColors.ink,
                              height: 1.1,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  PositionedDirectional(
                    top: 2,
                    end: 2,
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: IconButton(
                        tooltip: l10n.overlayCloseTooltip,
                        icon: const Icon(Icons.close, size: 16),
                        color: AppColors.inkFaint,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 28,
                          height: 28,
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
    );
  }
}
