import 'package:flutter/material.dart';
import 'package:swap_me/core/theming/app_colors.dart';

class AppDivider extends StatelessWidget {
  const AppDivider(
      {super.key, this.color, this.height, this.width, this.padding});
  final double? width;
  final double? height;
  final double? padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height ?? 2.0,
      color: color ?? context.colors.border,
      margin: const EdgeInsets.all(6),
    );
  }
}
