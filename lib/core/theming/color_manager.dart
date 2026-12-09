import 'package:flutter/material.dart';
import 'package:swap_me/core/theming/app_colors.dart';

/// The single place raw color values exist in SWAP.ME.
///
/// Everything else consumes semantic tokens via `context.colors`.
/// Light values preserve the app's original 2023 palette (deep blue
/// primary on a light grey background); dark is its counterpart for
/// the theme preference, even though no toggle UI exists yet.
abstract final class ColorManager {
  static const AppColors light = AppColors(
    background: Color(0xFFF5F5F5),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF000000),
    primary: Color(0xFF004A86),
    onPrimary: Color(0xFFFFFFFF),
    border: Color(0xFF989696),
    muted: Color(0xFF989696),
    error: Color(0xFFD32F2F),
    success: Color(0xFF2E7D32),
    warning: Color(0xFFF9A825),
  );

  static const AppColors dark = AppColors(
    background: Color(0xFF101418),
    surface: Color(0xFF1A2027),
    onSurface: Color(0xFFF5F5F5),
    primary: Color(0xFF5EA8D3),
    onPrimary: Color(0xFF06283D),
    border: Color(0xFF3A444E),
    muted: Color(0xFF9AA7B1),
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
