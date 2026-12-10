import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/routing/screen_args.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/core/widgets/loaders/app_shimmer_list.dart';
import 'package:swap_me/core/widgets/states/app_state_view.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_card.dart';
import 'package:swap_me/features/catalog/data/model/category_model.dart';
import 'package:swap_me/features/catalog/presentation/views/product_view.dart';
import 'package:swap_me/features/matching/presentation/views/matches_view.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';

/// Home: designed category grid in the Baddilha identity.
class HomeView extends StatelessWidget {
  const HomeView({super.key});
  static const String routeName = AppPaths.home;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SwapCubit, SwapStates>(
      listener: (context, state) {},
      builder: (context, state) {
        final cubit = SwapCubit.get(context);
        if (cubit.categoriesLoading && cubit.category.isEmpty) {
          return const AppShimmerList();
        }
        if (cubit.categoriesError != null && cubit.category.isEmpty) {
          return AppErrorView(onRetry: cubit.getCategoryData);
        }
        if (cubit.category.isEmpty) {
          return AppEmptyView(
            iconPath: AppAssets.iconCategories,
            title: context.l10n.noCategoriesYet,
          );
        }
        final matches = cubit.smartMatches;
        final recentlyViewed = cubit.recentlyViewedAds;
        final tripleCount = cubit.tripleChainProposals.length;
        return Column(
          children: [
            if (matches.isNotEmpty || tripleCount > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Card(
                  color: context.colors.background,
                  child: ListTile(
                    leading: AppIcon(
                      AppAssets.iconMatch,
                      color: context.colors.accent,
                    ),
                    title: Text(
                      '${context.l10n.matchesForYou} (${matches.length + tripleCount})',
                      style: context.textStyles.title,
                    ),
                    subtitle: Text(context.l10n.matchesForYouBody),
                    trailing: AppIcon(
                      AppAssets.iconChevronDown,
                      color: context.colors.muted,
                    ),
                    onTap: () =>
                        Navigator.pushNamed(context, MatchesView.routeName),
                  ),
                ),
              ),
            if (recentlyViewed.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    context.l10n.recentlyViewed,
                    style: context.textStyles.headline,
                  ),
                ),
              ),
              SizedBox(
                height: 168,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: recentlyViewed.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) => SizedBox(
                    width: 320,
                    child: AdCard(ad: recentlyViewed[index]),
                  ),
                ),
              ),
            ],
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.92,
                ),
                itemCount: cubit.category.length,
                itemBuilder: (context, index) =>
                    CategoryItem(categoryMainModel: cubit.category[index]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class CategoryItem extends StatelessWidget {
  const CategoryItem({super.key, required this.categoryMainModel});

  final CategoryMainModel categoryMainModel;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          SwapCubit.get(context).getProductData(categoryMainModel.cId);
          Navigator.pushNamed(
            context,
            ProductView.routeName,
            arguments: ScreenArgs(categoryMainModel: categoryMainModel),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: AppNetworkImage(
                imageUrl: categoryMainModel.image,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      categoryMainModel.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.title,
                    ),
                  ),
                  AppIcon(
                    AppAssets.iconSwap,
                    size: 22,
                    color: context.colors.accent,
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
