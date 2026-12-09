import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/loaders/app_shimmer_list.dart';
import 'package:swap_me/core/widgets/states/app_state_view.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_card.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';

/// The signed-in user's favorite ads, from
/// `users/{uid}/favorites`, with shimmer/empty/error states.
class FavoritesView extends StatefulWidget {
  const FavoritesView({super.key});
  static const String routeName = AppPaths.favorites;

  @override
  State<FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends State<FavoritesView> {
  @override
  void initState() {
    super.initState();
    SwapCubit.get(context).getFavoritesData();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.favorites, style: context.textStyles.headline),
      ),
      body: BlocBuilder<SwapCubit, SwapStates>(
        builder: (context, state) {
          final cubit = SwapCubit.get(context);
          if (cubit.favoritesLoading && cubit.visibleFavorites.isEmpty) {
            return const AppShimmerList();
          }
          if (cubit.favoritesError != null && cubit.visibleFavorites.isEmpty) {
            return AppErrorView(onRetry: cubit.getFavoritesData);
          }
          if (cubit.visibleFavorites.isEmpty) {
            return AppEmptyView(
              iconPath: AppAssets.iconHeart,
              title: l10n.noFavoritesYet,
              body: l10n.noFavoritesBody,
            );
          }
          return RefreshIndicator(
            onRefresh: cubit.getFavoritesData,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: cubit.visibleFavorites.length,
              separatorBuilder: (_, __) => Gaps.h12,
              itemBuilder: (context, index) =>
                  AdCard(ad: cubit.visibleFavorites[index]),
            ),
          );
        },
      ),
    );
  }
}
