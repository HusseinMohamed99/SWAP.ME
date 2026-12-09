import 'package:flutter/material.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/loaders/app_loading_indicator.dart';

/// Visual variants of [AppButton].
enum AppButtonVariant {
  primary,
  accent,
  secondary,
  outlined,
  text,
  destructive
}

/// The app's button, in the HayahBook core style: enum variants with
/// named constructors fixing the variant, [label] and [onPressed]
/// required, everything else optional with safe defaults.
///
/// Colors come only from `context.colors` tokens. The button disables
/// itself while [isLoading] (showing a small spinner instead of the
/// label) or when [onPressed] is null.
class AppButton extends StatelessWidget {
  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.iconPath,
    this.width,
    this.height = 48,
  }) : variant = AppButtonVariant.primary;

  const AppButton.accent({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.iconPath,
    this.width,
    this.height = 48,
  }) : variant = AppButtonVariant.accent;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.iconPath,
    this.width,
    this.height = 48,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.iconPath,
    this.width,
    this.height = 48,
  }) : variant = AppButtonVariant.outlined;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.iconPath,
    this.width,
    this.height = 48,
  }) : variant = AppButtonVariant.text;

  const AppButton.destructive({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.iconPath,
    this.width,
    this.height = 48,
  }) : variant = AppButtonVariant.destructive;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final String? iconPath;
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, foreground, border) = switch (variant) {
      AppButtonVariant.primary => (colors.primary, colors.onPrimary, null),
      AppButtonVariant.accent => (colors.accent, colors.onPrimary, null),
      AppButtonVariant.secondary => (colors.surface, colors.primary, null),
      AppButtonVariant.outlined => (
          Colors.transparent,
          colors.primary,
          colors.primary
        ),
      AppButtonVariant.text => (Colors.transparent, colors.primary, null),
      AppButtonVariant.destructive => (colors.error, colors.onPrimary, null),
    };
    final enabled = onPressed != null && !isLoading;
    return SizedBox(
      width: width,
      height: height,
      child: MaterialButton(
        onPressed: enabled ? onPressed : null,
        color: background,
        disabledColor: background.withValues(alpha: 0.5),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: border == null ? BorderSide.none : BorderSide(color: border),
        ),
        child: isLoading
            ? AppLoadingIndicator(size: 20, color: foreground)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (iconPath != null) ...[
                    AppIcon(iconPath!, size: 22, color: foreground),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: context.textStyles.title.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
