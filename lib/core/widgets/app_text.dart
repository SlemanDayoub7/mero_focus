import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_typography.dart';

/// Every variant maps 1:1 to a style in [AppTypography].
enum AppTextVariant {
  display,
  heading,
  title,
  body,
  bodyStrong,
  caption,
  label,
}

/// Text that always resolves its style from [AppTypography] and adds a
/// theme-aware ink. User text scaling from the OS is still respected.
class AppText extends StatelessWidget {
  final String text;
  final AppTextVariant variant;
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextDecoration? decoration;

  const AppText(
    this.text, {
    super.key,
    this.variant = AppTextVariant.body,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.decoration,
  });

  TextStyle _styleFor(
    BuildContext context,
    AppTextVariant variant,
    ColorScheme colors,
  ) {
    final family = AppTypography.familyOf(context);
    TextStyle styled(TextStyle base, Color color) =>
        base.copyWith(color: color, fontFamily: family);
    switch (variant) {
      case AppTextVariant.display:
        return styled(AppTypography.display, colors.onSurface);
      case AppTextVariant.heading:
        return styled(AppTypography.heading, colors.onSurface);
      case AppTextVariant.title:
        return styled(AppTypography.title, colors.onSurface);
      case AppTextVariant.body:
        return styled(AppTypography.body, colors.onSurface);
      case AppTextVariant.bodyStrong:
        return styled(AppTypography.bodyStrong, colors.onSurface);
      case AppTextVariant.caption:
        return styled(AppTypography.caption, colors.onSurfaceVariant);
      case AppTextVariant.label:
        return styled(AppTypography.label, colors.onSurfaceVariant);
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(context, variant, context.colors);
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: style.copyWith(color: color, decoration: decoration),
    );
  }
}
