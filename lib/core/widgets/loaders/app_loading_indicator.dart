import 'package:flutter/material.dart';
import 'package:swap_me/core/theming/app_colors.dart';

/// The app's single loading spinner.
///
/// Every loading state goes through here so the indicator's look
/// changes in one place; [color] defaults to the brand primary.
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({
    super.key,
    this.size = 24,
    this.color,
    this.strokeWidth = 2.5,
  });

  final double size;
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        color: color ?? context.colors.primary,
        strokeWidth: strokeWidth,
      ),
    );
  }
}
