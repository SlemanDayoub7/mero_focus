import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_font.dart';

/// A number printed as separate paper digits.
///
/// Each glyph is laid down on its own: a deterministic micro-rotation and a
/// hair of vertical drift, plus a hard [shade] under-print instead of a blurred
/// shadow. That is the same construction as the torn layers in the backdrop,
/// so the countdown belongs to the artwork rather than sitting on top of it.
///
/// [animate] swaps a changed digit like a fresh tile being pasted over the old
/// one; unchanged digits never rebuild. Digits use tabular figures and a fixed
/// advance, so `09:59` never changes width as the seconds tick.
class PaperNumber extends StatelessWidget {
  const PaperNumber(
    this.text, {
    super.key,
    required this.fontSize,
    required this.ink,
    required this.shade,
    this.shadowOffset,
    this.seed = 0,
    this.jitter = 1,
    this.animate = false,
    this.fontWeight = FontWeight.w700,
    this.letterSpacing = -1,
    this.semanticLabel,
  });

  final String text;
  final double fontSize;

  /// The paper the digits are printed on.
  final Color ink;

  /// The darker layer below them.
  final Color shade;

  /// Defaults to a downward offset proportional to [fontSize].
  final Offset? shadowOffset;

  /// Changes the wobble so two numbers side by side are never identical.
  final int seed;

  /// 0 removes the wobble entirely; 1 is the signature amount.
  final double jitter;

  final bool animate;
  final FontWeight fontWeight;
  final double letterSpacing;

  /// When set, the whole number is announced as one value. Without it the
  /// caller is responsible for semantics (the timer already excludes them).
  final String? semanticLabel;

  /// Advance of one Latin tabular digit, in em.
  static const double _digitEm = 0.62;

  @override
  Widget build(BuildContext context) {
    final offset = shadowOffset ?? Offset(0, fontSize * 0.055);
    final style = TextStyle(
      fontFamily: AppFonts.latin,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 1,
      letterSpacing: letterSpacing,
      color: ink,
      fontFeatures: const [FontFeature.tabularFigures()],
      shadows: <Shadow>[Shadow(color: shade, offset: offset)],
    );

    final rnd = math.Random(seed);
    final glyphs = <Widget>[];
    for (var i = 0; i < text.length; i++) {
      final char = text[i];
      if (char == ':') {
        // The colon is a printed mark, not a tile: no wobble, slightly smaller.
        glyphs.add(
          SizedBox(
            width: fontSize * 0.34,
            child: Center(
              child: Transform.translate(
                offset: Offset(0, -fontSize * 0.03),
                child: Text(
                  ':',
                  style: style.copyWith(shadows: const <Shadow>[]),
                ),
              ),
            ),
          ),
        );
        continue;
      }

      final angle =
          ((rnd.nextDouble() * 2) - 1) * 1.0 * jitter * math.pi / 180;
      final dy = ((rnd.nextDouble() * 2) - 1) * fontSize * 0.014 * jitter;

      Widget glyph = Transform.translate(
        offset: Offset(0, dy),
        child: Transform.rotate(
          angle: angle,
          child: Text(char, style: style),
        ),
      );

      if (animate) {
        glyph = AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, -0.16),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.center,
            children: <Widget>[
              ...previous,
              ?current,
            ],
          ),
          child: KeyedSubtree(key: ValueKey<String>(char), child: glyph),
        );
      }

      glyphs.add(
        SizedBox(
          width: fontSize * _digitEm,
          child: Center(child: glyph),
        ),
      );
    }

    final row = ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: glyphs,
      ),
    );

    return semanticLabel == null
        ? row
        : Semantics(label: semanticLabel, child: row);
  }
}

/// A run of text printed on a second, darker layer of paper.
///
/// Unlike [PaperNumber] this keeps the string whole, so Arabic joins, Latin
/// words and units all shape correctly. Only the hard under-print and the
/// optional tilt are added, which makes a metric look stamped rather than
/// rendered. Use it for values, never for body copy.
class PaperText extends StatelessWidget {
  const PaperText(
    this.text, {
    super.key,
    required this.style,
    required this.shade,
    this.shadowOffset = const Offset(0, 2),
    this.angle = 0,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticLabel,
  });

  final String text;
  final TextStyle style;
  final Color shade;
  final Offset shadowOffset;

  /// Tilt in degrees. Keep it at or below 1 for values inside a card.
  final double angle;

  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final printed = Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      style: style.copyWith(
        shadows: <Shadow>[Shadow(color: shade, offset: shadowOffset)],
      ),
    );
    if (angle == 0) return printed;
    return Transform.rotate(
      angle: angle * math.pi / 180,
      alignment: Alignment.center,
      child: printed,
    );
  }
}
