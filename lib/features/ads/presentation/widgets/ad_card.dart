import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/helpers/formatters/app_date_formatter.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/routing/screen_args.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/ads/presentation/views/ad_details_view.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_meta_widgets.dart';
import 'package:swap_me/features/catalog/data/model/category_model.dart';
import 'package:swap_me/features/catalog/data/model/product_model.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';

/// Heart toggle bound to the cubit's favorites. Filled accent heart
/// when the ad is a favorite, muted outline otherwise.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.ad});

  final AdsModel ad;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SwapCubit, SwapStates>(
      builder: (context, state) {
        final cubit = SwapCubit.get(context);
        final favorite = cubit.isFavorite(ad);
        return Semantics(
          button: true,
          label: favorite
              ? context.l10n.removeFromFavorites
              : context.l10n.addToFavorites,
          child: IconButton(
            tooltip: favorite
                ? context.l10n.removeFromFavorites
                : context.l10n.addToFavorites,
            onPressed: () => cubit.toggleFavorite(ad),
            icon: AppIcon(
              AppAssets.iconHeart,
              color: favorite ? context.colors.accent : context.colors.muted,
            ),
          ),
        );
      },
    );
  }
}

/// Availability chip shown on ad cards and details: violet "swapped"
/// once a swap request was accepted, soft blue "available" otherwise.
class AdStatusChip extends StatelessWidget {
  const AdStatusChip({super.key, required this.ad});

  final AdsModel ad;

  @override
  Widget build(BuildContext context) {
    final swapped = ad.isSwapped;
    final hidden = ad.isHidden;
    final color = hidden
        ? context.colors.error
        : swapped
            ? context.colors.accent
            : context.colors.secondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(
            hidden ? AppAssets.iconEyeOff : AppAssets.iconSwap,
            size: 14,
            color: color,
          ),
          Gaps.w4,
          Text(
            hidden
                ? context.l10n.adHiddenByAdmin
                : swapped
                    ? context.l10n.adSwapped
                    : context.l10n.adAvailable,
            style: context.textStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// One ad row used by search results and favorites, in the Baddilha
/// identity. Tapping opens the ad details (category/product args are
/// rebuilt from the ad's own names when the caller has none).
class AdCard extends StatelessWidget {
  const AdCard({super.key, required this.ad, this.onTap});

  final AdsModel ad;

  /// Optional hook run when the card is tapped, before navigation
  /// (search uses it to record the chosen result in history).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: [
        ad.name,
        if (ad.categoryName.isNotEmpty) ad.categoryName,
        if (ad.productName.isNotEmpty) ad.productName,
        ad.isSwapped
            ? l10n.adSwapped
            : ad.isHidden
                ? l10n.adHiddenByAdmin
                : l10n.adAvailable,
      ].join(', '),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            onTap?.call();
            Navigator.pushNamed(
              context,
              AdDetailsView.routeName,
              arguments: ScreenArgs(
                adsModel: ad,
                categoryMainModel: CategoryMainModel(
                  cId: '',
                  name: ad.categoryName,
                  image: '',
                ),
                productModel: ProductModel(
                  pId: '',
                  name: ad.productName,
                  image: '',
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: AppNetworkImage(
                    imageUrl: ad.image,
                    width: 84,
                    height: 84,
                    fit: BoxFit.cover,
                  ),
                ),
                Gaps.w12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ad.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.title,
                      ),
                      Gaps.h4,
                      AdStatusChip(ad: ad),
                      Gaps.h4,
                      AdLocationLine(ad: ad),
                      Gaps.h4,
                      AdMetaChips(ad: ad),
                      Gaps.h4,
                      if (ad.categoryName.isNotEmpty ||
                          ad.productName.isNotEmpty)
                        Row(
                          children: [
                            AppIcon(
                              AppAssets.iconTag,
                              size: 18,
                              color: context.colors.secondary,
                            ),
                            Gaps.w4,
                            Expanded(
                              child: Text(
                                [
                                  ad.categoryName,
                                  ad.productName,
                                ].where((s) => s.isNotEmpty).join(' • '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textStyles.caption.copyWith(
                                  color: context.colors.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      Gaps.h4,
                      Row(
                        children: [
                          AppIcon(
                            AppAssets.iconClock,
                            size: 18,
                            color: context.colors.secondary,
                          ),
                          Gaps.w4,
                          Text(
                            '${l10n.since} ${AppDateFormatter.daysBetween(DateTime.tryParse(ad.dateTime) ?? DateTime.now(), languageCode: Localizations.localeOf(context).languageCode)}',
                            style: context.textStyles.caption.copyWith(
                              color: context.colors.muted,
                            ),
                          ),
                        ],
                      ),
                      if (ad.swapProductName.isNotEmpty) ...[
                        Gaps.h4,
                        Row(
                          children: [
                            AppIcon(
                              AppAssets.iconSwap,
                              size: 18,
                              color: context.colors.accent,
                            ),
                            Gaps.w4,
                            Expanded(
                              child: Text(
                                '${l10n.wantsToSwapWith} ${ad.swapProductName}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textStyles.caption.copyWith(
                                  color: context.colors.accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                FavoriteButton(ad: ad),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
