import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:swap_me/features/shell/presentation/views/layout_view.dart';
import 'package:swap_me/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:swap_me/core/helpers/constants/app_constants.dart';
import 'package:swap_me/core/caching/caching_helper.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/auth/app_session.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/widgets/images/app_logo.dart';

class SplashGateView extends StatefulWidget {
  static const String routeName = AppPaths.splashGate;

  const SplashGateView({super.key});

  @override
  State<SplashGateView> createState() => _SplashGateViewState();
}

class _SplashGateViewState extends State<SplashGateView> {
  @override
  void initState() {
    Timer(const Duration(seconds: 2), () {
      AppSession.userId = CachingHelper.getString(AppConstants.userIdCacheKey);
      if (AppSession.userId != null) {
        Navigator.of(context).pushReplacementNamed(
          LayoutView.routeName,
        );
      } else {
        Navigator.of(context).pushReplacementNamed(
          OnboardingView.routeName,
        );
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
        elevation: 0,
        backgroundColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: context.colors.navy,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),
      backgroundColor: context.colors.navy,
      body: Center(
        child: AppLogo(size: 220, radius: 36),
      ),
    );
  }
}
