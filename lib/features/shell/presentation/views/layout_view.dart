import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swap_me/features/ads/presentation/views/add_ad_view.dart';
import 'package:swap_me/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:swap_me/core/routing/app_router.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/core/caching/caching_helper.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/helpers/constants/app_constants.dart';
import 'package:swap_me/core/routing/app_paths.dart';

class LayoutView extends StatelessWidget {
  const LayoutView({super.key});
  static const String routeName = AppPaths.layout;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SwapCubit, SwapStates>(
      listener: (context, state) {},
      builder: (context, state) {
        var cubit = SwapCubit.get(context);

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                onPressed: () {
                  logOut(context);
                },
                icon: SvgPicture.asset('assets/images/menu-left-alt.svg'),
              ),
            ],
            centerTitle: true,
            title: Text(
              cubit.titles[cubit.currentIndex],
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.bold,
                fontSize: 23,
              ),
            ),
            leading: Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: SvgPicture.asset('assets/images/Group 281.svg'),
            ),
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: context.colors.primary,
            shape: StadiumBorder(
              side: BorderSide(color: context.colors.surface, width: 0),
            ),
            onPressed: () {
              SwapCubit.get(context).getDataPro();
              SwapCubit.get(context).getCategoryData();
              Navigator.pushNamed(
                context,
                AddAdView.routeName,
              );
            },
            child: const Icon(Icons.add),
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          body: cubit.screens[cubit.currentIndex],
          bottomNavigationBar: BottomAppBar(
            color: context.colors.surface,
            elevation: 5,
            shape: const CircularNotchedRectangle(),
            notchMargin: 5,
            child: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              elevation: 0,
              // backgroundColor: Colors.transparent,
              currentIndex: cubit.currentIndex,
              onTap: (index) {
                cubit.changeBottomNav(index);
              },
              items: const [
                BottomNavigationBarItem(
                  icon: ImageIcon(AssetImage('assets/images/home.png')),
                  label: 'الرئيسية',
                ),
                BottomNavigationBarItem(
                  icon: ImageIcon(AssetImage('assets/images/bell.png')),
                  label: 'تنبيهاتى',
                ),
                BottomNavigationBarItem(
                  icon: ImageIcon(AssetImage('assets/images/tablet.png')),
                  label: 'إعلاناتى',
                ),
                BottomNavigationBarItem(
                  icon: ImageIcon(AssetImage('assets/images/user.png')),
                  label: 'حسابى',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void logOut(context) {
    CachingHelper.remove(AppConstants.userIdCacheKey).then((value) {
      if (value) {
        navigateAndFinish(context, routeName: OnboardingView.routeName);
        FirebaseAuth.instance.signOut();
        SwapCubit.get(context).changeBottomNav(0);
      }
    });
  }
}
