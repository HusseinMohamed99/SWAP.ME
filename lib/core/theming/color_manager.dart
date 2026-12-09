import 'package:flutter/material.dart';
import 'package:swap_me/core/theming/app_colors.dart';

/// The single place raw color values exist in Baddilha.
///
/// Everything else consumes semantic tokens via `context.colors`.
abstract final class ColorManager {
  /// Approved «بدّلها» identity palette, sampled from the 3D logo:
  /// navy night, hand blue, electric blue primary, violet action.
  static const AppColors light = AppColors(
    background: Color(0xFFEEF2FF),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF141736),
    primary: Color(0xFF2F6BFF),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF5B8DEF),
    accent: Color(0xFF7B4CF0),
    navy: Color(0xFF0E0F4F),
    border: Color(0xFFD6DEFA),
    muted: Color(0xFF626A94),
    error: Color(0xFFD32F2F),
    success: Color(0xFF2E7D32),
    warning: Color(0xFFF9A825),
  );

  static const AppColors dark = AppColors(
    background: Color(0xFF070A24),
    surface: Color(0xFF12163D),
    onSurface: Color(0xFFEEF2FF),
    primary: Color(0xFF5B8DEF),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF8FB2FF),
    accent: Color(0xFF9B74FF),
    navy: Color(0xFF0E0F4F),
    border: Color(0xFF2A3170),
    muted: Color(0xFFA7AFD9),
    error: Color(0xFFEF9A9A),
    success: Color(0xFF81C784),
    warning: Color(0xFFFFD54F),
  );

  /// Parses a server-provided hex color (`#RRGGBB` or `RRGGBB`)
  /// defensively: any malformed value returns [fallback] instead of
  /// throwing, because category/product colors come from Firestore
  /// documents the app does not control.
  static Color fromServerHex(String? hex, {required Color fallback}) {
    if (hex == null) return fallback;
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length != 6) return fallback;
    final value = int.tryParse(cleaned, radix: 16);
    if (value == null) return fallback;
    return Color(0xFF000000 | value);
  }
}
