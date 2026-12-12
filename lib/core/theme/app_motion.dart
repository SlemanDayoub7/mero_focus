import 'package:flutter/material.dart';

/// Motion tokens and the page transition of Mero Focus.
///
/// The brand behaves like paper being placed on a page: one decisive move,
/// then stillness. Nothing loops in the background and nothing overshoots.
/// These durations are the only ones used by the identity widgets so the whole
/// app feels cut from the same sheet.
abstract final class AppMotion {
  /// A control changing state (chip, toggle, press).
  static const Duration fast = Duration(milliseconds: 120);

  /// The default for layout and colour changes.
  static const Duration base = Duration(milliseconds: 240);

  /// A large surface entering or leaving.
  static const Duration slow = Duration(milliseconds: 420);

  /// The single assembly move of the collage backdrop.
  static const Duration assemble = Duration(milliseconds: 880);

  /// The paper is pressed: it moves *into* the page instead of bouncing.
  static const Curve press = Curves.easeOutQuad;

  /// Entrances settle quickly and do not overshoot.
  static const Curve enter = Curves.easeOutCubic;

  /// Exits leave without lingering.
  static const Curve exit = Curves.easeInCubic;

  /// True when the platform asks for reduced motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  /// [duration], or zero when the platform asks for reduced motion.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}

/// Slides a route up by a hair and fades it in, like a sheet being laid down.
///
/// Applied to every platform in [ThemeData.pageTransitionsTheme]; the subtle
/// movement reads as premium instead of theatrical, and it is skipped entirely
/// when the system asks for reduced motion.
class PaperPageTransitionsBuilder extends PageTransitionsBuilder {
  const PaperPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.reduced(context)) return child;

    final curved = CurvedAnimation(
      parent: animation,
      curve: AppMotion.enter,
      reverseCurve: AppMotion.exit,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position:
            Tween<Offset>(
              begin: const Offset(0, 0.035),
              end: Offset.zero,
            ).animate(curved),
        child: child,
      ),
    );
  }
}
