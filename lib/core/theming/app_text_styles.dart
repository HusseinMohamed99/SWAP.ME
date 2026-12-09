import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Semantic text styles, read through `context.textStyles`.
///
/// Built by [AppTextStyles.build] with an injected color so the same
/// scale works on light and dark surfaces; the Cairo family is the
/// app's Arabic-first typeface (it also covers Latin).
@immutable
class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const AppTextStyles({
    required this.display,
    required this.headline,
    required this.title,
    required this.body,
    required this.caption,
  });

  /// Splash / hero numbers.
  final TextStyle display;

  /// Screen titles.
  final TextStyle headline;

  /// Card and section titles.
  final TextStyle title;

  /// Default reading text.
  final TextStyle body;

  /// Hints, timestamps and secondary labels.
  final TextStyle caption;

  /// Builds the scale for [color] (the surface text color), with an
  /// optional [scale] multiplier for accessibility experiments.
  factory AppTextStyles.build({required Color color, double scale = 1}) {
    TextStyle style(double size, FontWeight weight) => GoogleFonts.cairo(
          fontSize: size * scale,
          fontWeight: weight,
          color: color,
        );
    return AppTextStyles(
      display: style(36, FontWeight.bold),
      headline: style(25, FontWeight.bold),
      title: style(17, FontWeight.w500),
      body: style(15, FontWeight.w400),
      caption: style(12, FontWeight.w500),
    );
  }

  @override
  AppTextStyles copyWith({
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? body,
    TextStyle? caption,
  }) {
    return AppTextStyles(
      display: display ?? this.display,
      headline: headline ?? this.headline,
      title: title ?? this.title,
      body: body ?? this.body,
      caption: caption ?? this.caption,
    );
  }

  @override
  AppTextStyles lerp(ThemeExtension<AppTextStyles>? other, double t) {
    if (other is! AppTextStyles) return this;
    return AppTextStyles(
      display: TextStyle.lerp(display, other.display, t)!,
      headline: TextStyle.lerp(headline, other.headline, t)!,
      title: TextStyle.lerp(title, other.title, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
    );
  }
}

/// `context.textStyles.title` — the only way widgets read text styles.
extension AppTextStylesX on BuildContext {
  AppTextStyles get textStyles =>
      Theme.of(this).extension<AppTextStyles>() ??
      AppTextStyles.build(color: Theme.of(this).colorScheme.onSurface);
}
