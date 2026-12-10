import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/features/ads/data/ad_lifecycle.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/core/widgets/app_divider.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/core/widgets/states/app_state_view.dart';
import 'package:swap_me/features/ads/presentation/views/edit_ad_view.dart';
import 'package:swap_me/core/helpers/formatters/app_date_formatter.dart';
import 'package:swap_me/core/routing/screen_args.dart';
import 'package:swap_me/features/ads/presentation/views/ad_details_view.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_card.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_meta_widgets.dart';
import 'package:swap_me/features/catalog/data/model/category_model.dart';
import 'package:swap_me/features/catalog/data/model/product_model.dart';
import 'package:swap_me/features/swap_requests/presentation/views/swap_requests_view.dart';

class MyAdsView extends StatelessWidget {
  const MyAdsView({super.key});
  static const String routeName = AppPaths.myAds;

  @override
  Widget build(BuildContext context) {
    final cubit = SwapCubit.get(context);
    return BlocConsumer<SwapCubit, SwapStates>(
      listener: (context, state) {
        if (state is RenewAdSuccessState) {
          showAppToast(
            text: context.l10n.adRenewed,
            state: AppToastState.success,
          );
        }
        if (state is RenewAdErrorState) {
          showAppToast(
            text: context.l10n.renewAdFailed,
            state: AppToastState.error,
          );
        }
      },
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
                  const Spacer(),
                  IconButton(
                    tooltip: context.l10n.swapRequests,
                    onPressed: () => Navigator.pushNamed(
                      context,
                      SwapRequestsView.routeName,
                    ),
                    icon: AppIcon(
                      AppAssets.iconSwap,
                      color: context.colors.accent,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: cubit.userAds.isEmpty
                    ? AppEmptyView(
                        iconPath: AppAssets.iconAdsBox,
                        title: context.l10n.noAdsToOffer,
                      )
                    : ListView.separated(
                        itemCount: cubit.userAds.length,
                        separatorBuilder: (context, index) =>
                            SizedBox(height: 10),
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
                    InkWell(
                      onTap: () => Navigator.pushNamed(
                        context,
                        AdDetailsView.routeName,
                        arguments: ScreenArgs(
                          adsModel: adsModel,
                          categoryMainModel: CategoryMainModel(
                            cId: '',
                            name: adsModel.categoryName,
                            image: '',
                          ),
                          productModel: ProductModel(
                            pId: '',
                            name: adsModel.productName,
                            image: '',
                          ),
                        ),
                      ),
                      child: Row(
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
                              padding: const EdgeInsets.symmetric(
                                vertical: 8.0,
                              ),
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
                                      AdStatusChip(ad: adsModel),
                                      if (AdExpiry.isExpired(
                                          adsModel, DateTime.now())) ...[
                                        SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: context.colors.error
                                                .withValues(alpha: 0.14),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            context.l10n.adExpired,
                                            style: context.textStyles.caption
                                                .copyWith(
                                              color: context.colors.error,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  SizedBox(height: 6),
                                  Row(
                                    children: [
                                      AppIcon(AppAssets.iconClock),
                                      SizedBox(width: 5),
                                      Text(
                                        '${context.l10n.since} ${AppDateFormatter.daysBetween(DateTime.tryParse(adsModel.dateTime) ?? DateTime.now(), languageCode: Localizations.localeOf(context).languageCode)}',
                                        style: GoogleFonts.cairo(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                  AdLocationLine(ad: adsModel),
                                  SizedBox(height: 4),
                                  AdMetaChips(ad: adsModel),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const AppDivider(),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: () => Navigator.pushNamed(
                              context,
                              EditAdView.routeName,
                              arguments: adsModel,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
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
                                    AppAssets.iconEdit,
                                    color: context.colors.muted,
                                  ),
                                  Text(
                                    context.l10n.edit,
                                    style: GoogleFonts.cairo(
                                      color: context.colors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (adsModel.isAvailable &&
                              AdExpiry.isExpired(adsModel, DateTime.now()))
                            InkWell(
                              onTap: () =>
                                  SwapCubit.get(context).renewAd(adsModel),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                width: 60,
                                padding: const EdgeInsets.all(2),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: context.colors.background,
                                ),
                                child: Column(
                                  children: [
                                    AppIcon(
                                      AppAssets.iconClock,
                                      color: context.colors.accent,
                                    ),
                                    Text(
                                      context.l10n.renewAd,
                                      style: GoogleFonts.cairo(
                                        color: context.colors.accent,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          InkWell(
                            onTap: () => _confirmDelete(context, adsModel),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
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
                          ),
                        ],
                      ),
                    ),
                    const AppDivider(),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: AdStatsRow(
                        ad: adsModel,
                        incomingRequestsCount: SwapCubit.get(context)
                            .incomingRequestsCountForAd(adsModel.adId),
                      ),
                    ),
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

/// Delete confirmation for one of my ads; deletion itself is in
/// SwapCubit.deleteAd and the Firestore rules keep it owner-only.
void _confirmDelete(BuildContext context, AdsModel ad) {
  final l10n = context.l10n;
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.deleteAdConfirmTitle),
      content: Text(l10n.deleteAdConfirmBody),
      actions: [
        AppButton.text(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(dialogContext),
        ),
        AppButton.destructive(
          label: l10n.delete,
          onPressed: () async {
            Navigator.pop(dialogContext);
            final deleted = await SwapCubit.get(context).deleteAd(ad);
            if (!context.mounted) return;
            showAppToast(
              text: deleted ? l10n.adDeleted : l10n.somethingWentWrong,
              state: deleted ? AppToastState.success : AppToastState.error,
            );
          },
        ),
      ],
    ),
  );
}
