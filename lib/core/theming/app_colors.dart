import 'package:flutter/material.dart';
import 'package:swap_me/core/theming/color_manager.dart';

/// Semantic color tokens for SWAP.ME.
///
/// Widgets read colors through `context.colors` and never use raw
/// `Color(0x...)` values; the raw values live only in [ColorManager].
/// The field set is deliberately small (scaled to this app): surfaces,
/// text on them, brand primary, borders and status colors.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.onSurface,
    required this.primary,
    required this.onPrimary,
    required this.border,
    required this.muted,
    required this.error,
    required this.success,
    required this.warning,
  });

  /// Scaffold background behind cards.
  final Color background;

  /// Card / sheet surface.
  final Color surface;

  /// Primary text and icons on [surface] and [background].
  final Color onSurface;

  /// Brand color: buttons, app bar titles, selected nav item.
  final Color primary;

  /// Text and icons drawn on [primary].
  final Color onPrimary;

  /// Hairlines and input borders.
  final Color border;

  /// Secondary text, hints and disabled icons.
  final Color muted;

  /// Errors and destructive actions.
  final Color error;

  /// Success states (toasts, confirmations).
  final Color success;

  /// Warnings.
  final Color warning;

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? onSurface,
    Color? primary,
    Color? onPrimary,
    Color? border,
    Color? muted,
    Color? error,
    Color? success,
    Color? warning,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      onSurface: onSurface ?? this.onSurface,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      border: border ?? this.border,
      muted: muted ?? this.muted,
      error: error ?? this.error,
      success: success ?? this.success,
      warning: warning ?? this.warning,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      border: Color.lerp(border, other.border, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      error: Color.lerp(error, other.error, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

/// `context.colors.primary` — the only way widgets should read colors.
extension AppColorsX on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? ColorManager.light;
}
