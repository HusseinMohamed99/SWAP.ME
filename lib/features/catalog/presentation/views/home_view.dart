import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/routing/screen_args.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/features/catalog/data/model/category_model.dart';
import 'package:swap_me/features/catalog/presentation/views/product_view.dart';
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
        if (cubit.category.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIcon(
                  AppAssets.iconCategories,
                  size: 72,
                  color: context.colors.secondary,
                ),
                Gaps.h16,
                Text(context.l10n.noCategoriesYet),
              ],
            ),
          );
        }
        return GridView.builder(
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
