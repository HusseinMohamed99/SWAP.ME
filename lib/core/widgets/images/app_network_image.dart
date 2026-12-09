import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';

/// Network image that is cached, shows a shimmer placeholder while
/// loading, and shows an icon instead of a broken image on error
/// or when the URL is empty.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.trim().isEmpty) {
      return _placeholder(context, iconPath: AppAssets.iconImage);
    }
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => Shimmer.fromColors(
        baseColor: context.colors.border,
        highlightColor: context.colors.background,
        child: Container(
          width: width,
          height: height,
          color: context.colors.surface,
        ),
      ),
      errorWidget: (context, url, error) =>
          _placeholder(context, iconPath: AppAssets.iconImage),
    );
  }

  Widget _placeholder(BuildContext context, {required String iconPath}) {
    return Container(
      width: width,
      height: height,
      color: context.colors.background,
      alignment: Alignment.center,
      child: AppIcon(iconPath, color: context.colors.muted),
    );
  }
}
