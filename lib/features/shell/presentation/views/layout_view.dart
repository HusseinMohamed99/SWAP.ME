import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/features/ads/presentation/views/add_ad_view.dart';
import 'package:swap_me/features/ads/presentation/views/ads_search_view.dart';
import 'package:swap_me/features/chat/presentation/views/chats_view.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/deep_link/ad_link.dart';
import 'package:swap_me/features/ads/presentation/views/ad_by_id_view.dart';
import 'package:swap_me/core/widgets/images/app_logo.dart';

/// App shell: logo header, custom flat nav icons, accent add button.
class LayoutView extends StatefulWidget {
  const LayoutView({super.key});
  static const String routeName = AppPaths.layout;

  @override
  State<LayoutView> createState() => _LayoutViewState();
}

class _LayoutViewState extends State<LayoutView> {
  @override
  void initState() {
    super.initState();
    // Phase E: a cold-start deep link parked its ad id; open it
    // now that the signed-in shell is on screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final adId = DeepLinkInbox.consume();
      if (adId == null || !mounted) return;
      Navigator.pushNamed(
        context,
        AdByIdView.routeName,
        arguments: adId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SwapCubit, SwapStates>(
      listener: (context, state) {},
      builder: (context, state) {
        final cubit = SwapCubit.get(context);
        final l10n = context.l10n;
        final titles = [
          l10n.categories,
          l10n.notifications,
          l10n.myAds,
          l10n.profile
        ];
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            centerTitle: true,
            title: Text(
              titles[cubit.currentIndex],
              style: context.textStyles.headline.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            leading: Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: const AppLogo(size: 40, radius: 12),
            ),
            actions: [
              IconButton(
                tooltip: l10n.chats,
                onPressed: () =>
                    Navigator.pushNamed(context, ChatsView.routeName),
                icon: Badge(
                  isLabelVisible: cubit.unreadChatsCount > 0,
                  label: Text('${cubit.unreadChatsCount}'),
                  child: AppIcon(
                    AppAssets.iconChat,
                    color: context.colors.primary,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.searchAds,
                onPressed: () =>
                    Navigator.pushNamed(context, AdsSearchView.routeName),
                icon: AppIcon(
                  AppAssets.iconSearch,
                  color: context.colors.primary,
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            tooltip: l10n.addAd,
            shape: const CircleBorder(),
            onPressed: () {
              SwapCubit.get(context).getDataPro();
              SwapCubit.get(context).getCategoryData();
              Navigator.pushNamed(context, AddAdView.routeName);
            },
            child: AppIcon(
              AppAssets.iconAdd,
              color: context.colors.onPrimary,
            ),
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          body: cubit.screens[cubit.currentIndex],
          bottomNavigationBar: BottomAppBar(
            color: context.colors.surface,
            elevation: 0,
            shape: const CircularNotchedRectangle(),
            notchMargin: 6,
            child: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              elevation: 0,
              backgroundColor: Colors.transparent,
              currentIndex: cubit.currentIndex,
              onTap: cubit.changeBottomNav,
              items: [
                _item(context, AppAssets.iconHome, l10n.home,
                    cubit.currentIndex == 0),
                BottomNavigationBarItem(
                  icon: Badge(
                    isLabelVisible: cubit.unreadNotificationsCount > 0,
                    label: Text('${cubit.unreadNotificationsCount}'),
                    child: AppIcon(
                      AppAssets.iconBell,
                      color: cubit.currentIndex == 1
                          ? context.colors.primary
                          : context.colors.muted,
                    ),
                  ),
                  label: l10n.notifications,
                ),
                _item(context, AppAssets.iconAdsBox, l10n.myAds,
                    cubit.currentIndex == 2),
                _item(context, AppAssets.iconUser, l10n.profile,
                    cubit.currentIndex == 3),
              ],
            ),
          ),
        );
      },
    );
  }

  BottomNavigationBarItem _item(
    BuildContext context,
    String icon,
    String label,
    bool selected,
  ) {
    return BottomNavigationBarItem(
      icon: AppIcon(
        icon,
        color: selected ? context.colors.primary : context.colors.muted,
      ),
      label: label,
    );
  }
}
