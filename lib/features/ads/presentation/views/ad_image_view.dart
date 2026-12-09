import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/core/routing/screen_args.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';

class AdImageView extends StatelessWidget {
  const AdImageView({super.key});
  static const String routeName = AppPaths.adImage;

  @override
  Widget build(BuildContext context) {
    final screenArgs =
        ModalRoute.of(context)?.settings.arguments as ScreenArgs?;
    final ads = screenArgs?.adsModel;
    if (ads == null) {
      return Scaffold(body: Center(child: Text(context.l10n.noData)));
    }
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: AppIcon(
              AppAssets.iconBack,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            AppNetworkImage(
              imageUrl: ads.image,
              width: double.infinity,
              height: 400,
              fit: BoxFit.fill,
            ),
            SizedBox(height: 50),
            Text(
              '1/2',
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Gaps.h20,
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(40),
                      child: AppNetworkImage(
                        imageUrl: ads.image,
                        height: 200,
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(40),
                      child: AppNetworkImage(
                        imageUrl: ads.image,
                        height: 200,
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
