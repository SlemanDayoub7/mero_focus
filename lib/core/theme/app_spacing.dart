import 'dart:ui';

/// Spacing and sizing tokens.
///
/// Spacing follows a 4 px grid; the larger steps sit one notch tighter than
/// the old 8 px scale so the smaller type keeps the same visual density
/// instead of gaining air. A few radii are tuned to the card system
/// (`radiusCard` / `radiusInner`) and are intentionally not multiples of 4.
///
/// `minTouchTarget` follows Material/Accessibility guidance (48 dp Android,
/// 44 pt iOS) and is the minimum height of every tappable control.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 28;
  static const double xxl = 40;

  static const double radiusSm = 12;
  static const double radiusMd = 18;
  static const double radiusLg = 24;
  static const double radiusXl = 32;

  /// Outer card radius shared by every card in the app.
  static const double radiusCard = 14;

  /// Inner block radius used for stat boxes and controls inside a card.
  static const double radiusInner = 10;

  /// Radius of a cut piece of paper: almost square, just enough that a corner
  /// is not a needle.
  static const double radiusPaper = 4;

  /// Hard, blur-free offset that lifts paper off the page.
  static const Offset paperShadow = Offset(3, 3);

  /// Minimum tap target and spacing between adjacent targets.
  static const double minTouchTarget = 48;
  static const double touchTargetGap = 8;

  /// Default height for buttons and chips.
  static const double controlHeight = 48;

  /// Horizontal padding of a standard screen.
  static const double screenPadding = 16;
}
