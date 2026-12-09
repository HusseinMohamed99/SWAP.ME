import 'package:flutter/material.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/routing/screen_args.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';

/// Full-screen ad photo gallery: swipe through every photo, with a
/// counter and tappable thumbnails. Opens on the photo tapped in
/// the details carousel.
class AdImageView extends StatefulWidget {
  const AdImageView({super.key});
  static const String routeName = AppPaths.adImage;

  @override
  State<AdImageView> createState() => _AdImageViewState();
}

class _AdImageViewState extends State<AdImageView> {
  PageController? _controller;
  int _index = 0;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final args = ModalRoute.of(context)?.settings.arguments as ScreenArgs?;
    final count = args?.adsModel?.allImages.length ?? 0;
    _index = count == 0 ? 0 : (args?.imageIndex ?? 0).clamp(0, count - 1);
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as ScreenArgs?;
    final ads = args?.adsModel;
    if (ads == null) {
      return Scaffold(body: Center(child: Text(context.l10n.noData)));
    }
    final images = ads.allImages;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: AppIcon(AppAssets.iconBack),
          ),
        ],
        title: Text(
          images.isEmpty ? '0/0' : '${_index + 1}/${images.length}',
          style: context.textStyles.title,
        ),
        centerTitle: true,
      ),
      body: images.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(20),
              child: AppNetworkImage(
                imageUrl: '',
                width: double.infinity,
                height: 400,
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: images.length,
                    onPageChanged: (index) => setState(() => _index = index),
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.all(20),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: AppNetworkImage(
                          imageUrl: images[index],
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
                if (images.length > 1) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < images.length; i++)
                        Container(
                          width: i == _index ? 22 : 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: i == _index
                                ? context.colors.accent
                                : context.colors.border,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                    ],
                  ),
                  Gaps.h16,
                  SizedBox(
                    height: 72,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: images.length,
                      separatorBuilder: (_, __) => Gaps.w12,
                      itemBuilder: (context, index) => InkWell(
                        onTap: () => _controller?.animateToPage(
                          index,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: index == _index
                                  ? context.colors.accent
                                  : context.colors.border,
                              width: index == _index ? 2.5 : 1,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: AppNetworkImage(
                              imageUrl: images[index],
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Gaps.h20,
                ],
              ],
            ),
    );
  }
}
