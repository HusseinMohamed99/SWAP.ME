import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';

/// The Baddilha logo — the app's only 3D artwork, shown wherever the
/// brand mark appears (splash, onboarding, shell header, profile).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 48, this.radius = 14});

  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SvgPicture.asset(
        AppAssets.logoSvg,
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }
}
