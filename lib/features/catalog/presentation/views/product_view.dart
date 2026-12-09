import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/core/routing/screen_args.dart';
import 'package:swap_me/features/catalog/data/model/category_model.dart';
import 'package:swap_me/features/catalog/data/model/product_model.dart';
import 'package:swap_me/features/ads/presentation/views/add_ad_view.dart';
import 'package:swap_me/features/ads/presentation/views/ads_view.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';

class ProductView extends StatelessWidget {
  const ProductView({super.key});

  static const String routeName = AppPaths.products;

  @override
  Widget build(BuildContext context) {
    final screenArgs =
        ModalRoute.of(context)?.settings.arguments as ScreenArgs?;
    if (screenArgs == null) {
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
                icon: AppIcon(
                  AppAssets.iconBack,
                ),
              ),
            ],
            title: Text(
              screenArgs.categoryMainModel.name,
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                ProductList(categoryMainModel: screenArgs.categoryMainModel),
                AppButton.primary(
                  label: context.l10n.addAd,
                  onPressed: () {
                    SwapCubit.get(context).getDataPro();
                    SwapCubit.get(context).getCategoryData();
                    Navigator.pushNamed(context, AddAdView.routeName);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class ProductList extends StatelessWidget {
  const ProductList({
    super.key,
    required this.categoryMainModel,
  });

  final CategoryMainModel categoryMainModel;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SwapCubit, SwapStates>(
      listener: (context, state) {},
      builder: (context, state) {
        final cubit = SwapCubit.get(context);
        if (cubit.productModel.isEmpty) {
          return Center(child: Text(context.l10n.noProductsYet));
        }
        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                itemBuilder: (context, index) {
                  return ProductItem(
                    categoryMainModel,
                    productModel: cubit.productModel[index],
                  );
                },
                separatorBuilder: (context, _) {
                  return Gaps.h20;
                },
                itemCount: cubit.productModel.length,
              ),
            ),
            SizedBox(height: 60),
          ],
        );
      },
    );
  }
}

class ProductItem extends StatelessWidget {
  const ProductItem(
    this.categoryMainModel, {
    super.key,
    required this.productModel,
  });

  final ProductModel productModel;
  final CategoryMainModel categoryMainModel;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        SwapCubit.get(context).getADSData(productModel.name);
        Navigator.pushNamed(
          context,
          AdsView.routeName,
          arguments: ScreenArgs(
            productModel: productModel,
            categoryMainModel: categoryMainModel,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        width: double.infinity,
        height: 90,
        color: context.colors.surface,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            ClipOval(
              child: AppNetworkImage(
                imageUrl: productModel.image,
                width: 90,
                height: 90,
              ),
            ),
            SizedBox(width: 60),
            Text(
              productModel.name,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(),
            ),
          ],
        ),
      ),
    );
  }
}
