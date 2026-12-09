import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/theming/color_manager.dart';

/// Builds the app themes from the design tokens.
///
/// [light] and [dark] share one [_build] so they can only differ in
/// their [AppColors] instance and brightness — component themes,
/// text scale and extensions are assembled once, from the tokens.
abstract final class ThemingManager {
  static ThemeData get light => _build(ColorManager.light, Brightness.light);
  static ThemeData get dark => _build(ColorManager.dark, Brightness.dark);

  static ThemeData _build(AppColors colors, Brightness brightness) {
    final textStyles = AppTextStyles.build(color: colors.onSurface);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: colors.primary,
      brightness: brightness,
    ).copyWith(
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      surface: colors.surface,
      onSurface: colors.onSurface,
      error: colors.error,
    );
    return ThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      cardColor: colors.surface,
      extensions: [colors, textStyles],
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: colors.background,
        foregroundColor: colors.onSurface,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: colors.background,
          systemNavigationBarColor: colors.background,
          statusBarIconBrightness: brightness == Brightness.light
              ? Brightness.dark
              : Brightness.light,
        ),
      ),
      textTheme: TextTheme(
        displayLarge: textStyles.display,
        headlineMedium: textStyles.headline,
        titleLarge: textStyles.title,
        titleMedium: textStyles.body,
        titleSmall: textStyles.caption,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.border),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface,
        selectedColor: colors.primary,
        side: BorderSide(color: colors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.accent,
        foregroundColor: colors.onPrimary,
        elevation: 0,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colors.surface,
        elevation: 0,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedItemColor: colors.primary,
        unselectedItemColor: colors.muted,
      ),
    );
  }
}
