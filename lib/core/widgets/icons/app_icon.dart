import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/theming/app_colors.dart';

/// A flat custom Baddilha icon (SVG asset from [AppAssets]).
///
/// The stroke follows [color] (theme primary by default) through
/// `currentColor`; the violet swap dot baked into each asset stays
/// violet as the identity signature. The only 3D artwork in the app
/// is the logo, never these icons.
class AppIcon extends StatelessWidget {
  const AppIcon(this.asset, {super.key, this.size = 24, this.color});

  final String asset;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final icon = SvgPicture.asset(
      asset,
      width: size,
      height: size,
      theme: SvgTheme(currentColor: color ?? context.colors.primary),
    );
    // The back chevron points left in LTR; mirror it in RTL.
    if (asset == AppAssets.iconBack &&
        Directionality.of(context) == TextDirection.rtl) {
      return Transform.flip(flipX: true, child: icon);
    }
    return icon;
  }
}
