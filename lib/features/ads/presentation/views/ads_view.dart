import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/core/routing/screen_args.dart';
import 'package:swap_me/features/catalog/data/model/category_model.dart';
import 'package:swap_me/features/catalog/data/model/product_model.dart';
import 'package:swap_me/features/ads/presentation/views/ad_details_view.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/helpers/formatters/app_date_formatter.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/loaders/app_shimmer_list.dart';
import 'package:swap_me/core/widgets/states/app_state_view.dart';
import 'package:swap_me/features/ads/data/ad_options.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_card.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_meta_widgets.dart';

class AdsView extends StatelessWidget {
  const AdsView({super.key});
  static const String routeName = AppPaths.ads;

  @override
  Widget build(BuildContext context) {
    final screenArgs =
        ModalRoute.of(context)?.settings.arguments as ScreenArgs?;
    final product = screenArgs?.productModel;
    if (screenArgs == null || product == null) {
      return Scaffold(body: Center(child: Text(context.l10n.noData)));
    }
    return BlocConsumer<SwapCubit, SwapStates>(
      listener: (context, state) {},
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: AppIcon(AppAssets.iconBack),
              ),
            ],
            title: Text(
              product.name,
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),
          body: AdsList(screenArgs.categoryMainModel, product),
        );
      },
    );
  }
}

class AdsList extends StatelessWidget {
  const AdsList(this.categoryMainModel, this.productModel, {super.key});

  final CategoryMainModel categoryMainModel;
  final ProductModel productModel;

  @override
  Widget build(BuildContext context) {
    final cubit = SwapCubit.get(context);
    if (cubit.adsLoading && cubit.adsNewModel.isEmpty) {
      return const AppShimmerList();
    }
    if (cubit.visibleAdsNewModel.isEmpty) {
      return AppEmptyView(
        iconPath: AppAssets.iconAdsBox,
        title: context.l10n.noAdsYet,
      );
    }
    final results = cubit.filteredAdsNewModel;
    return Column(
      children: [
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _cityChip(
                context,
                label: context.l10n.allCities,
                selected: cubit.adsListCityFilter == null,
                onTap: () => cubit.setAdsListCityFilter(null),
              ),
              for (final cityId in cubit.adsListFilterCities)
                _cityChip(
                  context,
                  label: AdOptions.cityLabel(
                    cityId,
                    Localizations.localeOf(context).languageCode,
                  ),
                  selected: cubit.adsListCityFilter == cityId,
                  onTap: () => cubit.setAdsListCityFilter(
                    cubit.adsListCityFilter == cityId ? null : cityId,
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? AppEmptyView(
                  iconPath: AppAssets.iconSearch,
                  title: context.l10n.noSearchResults,
                  body: context.l10n.noSearchResultsBody,
                )
              : ListView.separated(
                  itemBuilder: (context, index) {
                    return AdsItem(
                      categoryMainModel,
                      productModel,
                      adsModel: results[index],
                    );
                  },
                  separatorBuilder: (context, _) {
                    return SizedBox(height: 10);
                  },
                  itemCount: results.length,
                ),
        ),
      ],
    );
  }
}

Widget _cityChip(
  BuildContext context, {
  required String label,
  required bool selected,
  required VoidCallback onTap,
}) {
  final colors = context.colors;
  return Padding(
    padding: const EdgeInsetsDirectional.only(end: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: colors.primary,
      backgroundColor: colors.surface,
      labelStyle: TextStyle(
        color: selected ? colors.onPrimary : colors.onSurface,
      ),
      side: BorderSide(color: selected ? colors.primary : colors.border),
      showCheckmark: false,
    ),
  );
}

class AdsItem extends StatelessWidget {
  const AdsItem(
    this.categoryMainModel,
    this.productModel, {
    super.key,
    required this.adsModel,
  });

  final ProductModel productModel;
  final CategoryMainModel categoryMainModel;
  final AdsModel adsModel;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SwapCubit, SwapStates>(
      listener: (context, state) {},
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () {
              Navigator.pushNamed(
                context,
                AdDetailsView.routeName,
                arguments: ScreenArgs(
                  adsModel: adsModel,
                  productModel: productModel,
                  categoryMainModel: categoryMainModel,
                ),
              );
            },
            child: Column(
              children: [
                Container(
                  constraints: const BoxConstraints(minHeight: 150),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(20),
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
                            fit: BoxFit.fill,
                            height: 200,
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
                              SizedBox(height: 5),
                              Row(
                                children: [
                                  Expanded(
                                    child: AppButton.primary(
                                      label: SwapCubit.get(context)
                                              .userModel
                                              ?.phone ??
                                          '',
                                      onPressed: () {},
                                    ),
                                  ),
                                  Gaps.w20,
                                  FavoriteButton(ad: adsModel),
                                ],
                              ),
                            ],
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
      },
    );
  }
}
