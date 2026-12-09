import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/core/routing/screen_args.dart';
import 'package:swap_me/features/catalog/data/model/category_model.dart';
import 'package:swap_me/features/catalog/presentation/views/product_view.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/routing/app_paths.dart';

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
          return const Center(child: Text('لا توجد أقسام بعد'));
        }
        return ListView.separated(
          itemBuilder: (context, index) {
            return CategoryItem(categoryMainModel: cubit.category[index]);
          },
          separatorBuilder: (context, _) {
            return Gaps.h20;
          },
          itemCount: cubit.category.length,
        );
      },
    );
  }
}

class CategoryItem extends StatelessWidget {
  const CategoryItem({
    super.key,
    required this.categoryMainModel,
  });

  final CategoryMainModel categoryMainModel;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        SwapCubit.get(context).getProductData(categoryMainModel.cId);
        Navigator.pushNamed(
          context,
          ProductView.routeName,
          arguments: ScreenArgs(categoryMainModel: categoryMainModel),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        width: double.infinity,
        height: 90,
        color: context.colors.surface,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ClipOval(
              child: AppNetworkImage(
                imageUrl: categoryMainModel.image,
                width: 90,
                height: 90,
              ),
            ),
            Text(
              categoryMainModel.name,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(),
            ),
            const Icon(
              Icons.arrow_back_ios_new,
            ),
          ],
        ),
      ),
    );
  }
}
