import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/core/widgets/app_divider.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';

class MyAdsView extends StatelessWidget {
  const MyAdsView({super.key});
  static const String routeName = AppPaths.myAds;

  @override
  Widget build(BuildContext context) {
    final cubit = SwapCubit.get(context);
    return BlocConsumer<SwapCubit, SwapStates>(
      listener: (context, state) {},
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    context.l10n.adsLabel,
                    style: GoogleFonts.cairo(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    '${cubit.userAds.length}',
                    style: GoogleFonts.cairo(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: cubit.userAds.length,
                  separatorBuilder: (context, index) => SizedBox(height: 10),
                  itemBuilder: (context, index) =>
                      (buildAdsItem(context, cubit.userAds[index])),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildAdsItem(context, AdsModel adsModel) {
    return BlocConsumer<SwapCubit, SwapStates>(
      listener: (context, state) {},
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: AppNetworkImage(
                              imageUrl: adsModel.image,
                              width: 105,
                              height: 100,
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  adsModel.name,
                                  style: GoogleFonts.cairo(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Row(
                                  children: [
                                    AppIcon(
                                      AppAssets.iconClock,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      context.l10n.anHourAgo,
                                      style: GoogleFonts.cairo(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    AppIcon(
                                      AppAssets.iconLocation,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      context.l10n.cairoEgypt,
                                      style: GoogleFonts.cairo(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const AppDivider(),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 60,
                            padding: const EdgeInsets.all(2),
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: context.colors.background,
                            ),
                            child: Column(
                              children: [
                                AppIcon(AppAssets.iconEdit,
                                    color: context.colors.muted),
                                Text(
                                  context.l10n.edit,
                                  style: GoogleFonts.cairo(
                                    color: context.colors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 60,
                            padding: const EdgeInsets.all(2),
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: context.colors.background,
                            ),
                            child: Column(
                              children: [
                                AppIcon(
                                  AppAssets.iconTrash,
                                  color: context.colors.error,
                                ),
                                Text(
                                  context.l10n.delete,
                                  style: GoogleFonts.cairo(
                                    color: context.colors.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 60,
                            padding: const EdgeInsets.all(2),
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: context.colors.background,
                            ),
                            child: Column(
                              children: [
                                AppIcon(
                                  AppAssets.iconEye,
                                  color: context.colors.muted,
                                ),
                                Text(
                                  '10',
                                  style: GoogleFonts.cairo(
                                    color: context.colors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 60,
                            padding: const EdgeInsets.all(2),
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: context.colors.background,
                            ),
                            child: Column(
                              children: [
                                AppIcon(
                                  AppAssets.iconShare,
                                  color: context.colors.muted,
                                ),
                                Text(
                                  context.l10n.share,
                                  style: GoogleFonts.cairo(
                                    color: context.colors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const AppDivider(),
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          AppIcon(
                            AppAssets.iconStar,
                          ),
                          AppIcon(
                            AppAssets.iconStar,
                          ),
                          AppIcon(
                            AppAssets.iconStar,
                          ),
                          AppIcon(
                            AppAssets.iconStar,
                          ),
                          AppIcon(
                            AppAssets.iconStar,
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
