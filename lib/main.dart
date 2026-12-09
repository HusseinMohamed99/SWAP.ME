import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:swap_me/firebase_options.dart';
import 'package:swap_me/features/ads/presentation/views/add_ad_view.dart';
import 'package:swap_me/features/ads/presentation/views/ad_details_view.dart';
import 'package:swap_me/features/ads/presentation/views/ads_view.dart';
import 'package:swap_me/features/ads/presentation/views/ad_image_view.dart';
import 'package:swap_me/features/auth/presentation/views/email_verify_view.dart';
import 'package:swap_me/features/catalog/presentation/views/home_view.dart';
import 'package:swap_me/features/shell/presentation/views/layout_view.dart';
import 'package:swap_me/features/ads/presentation/views/my_ads_view.dart';
import 'package:swap_me/features/ads/presentation/views/ads_search_view.dart';
import 'package:swap_me/features/ads/presentation/views/favorites_view.dart';
import 'package:swap_me/features/ads/presentation/views/edit_ad_view.dart';
import 'package:swap_me/features/swap_requests/presentation/views/swap_requests_view.dart';
import 'package:swap_me/features/notifications/presentation/views/notifications_view.dart';
import 'package:swap_me/features/auth/presentation/views/forgot_password_view.dart';
import 'package:swap_me/features/catalog/presentation/views/product_view.dart';
import 'package:swap_me/features/profile/presentation/views/profile_view.dart';
import 'package:swap_me/features/auth/presentation/views/sign_in_view.dart';
import 'package:swap_me/features/auth/presentation/views/sign_up_view.dart';
import 'package:swap_me/features/splash/presentation/views/splash_gate_view.dart';
import 'package:swap_me/features/splash/presentation/views/splash_view.dart';
import 'package:swap_me/features/onboarding/presentation/views/welcome_view.dart';
import 'package:swap_me/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:swap_me/core/logs/app_bloc_observer.dart';
import 'package:swap_me/core/helpers/constants/app_constants.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/core/caching/caching_helper.dart';
import 'package:swap_me/core/localization/app_localizations.dart';
import 'package:swap_me/core/auth/app_session.dart';
import 'package:swap_me/core/preferences/app_preferences_cubit.dart';
import 'package:swap_me/core/theming/theming_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await CachingHelper.init();

  AppSession.userId = CachingHelper.getString(AppConstants.userIdCacheKey);
  Bloc.observer = AppBlocObserver();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AppPreferencesCubit()),
        BlocProvider(
          create: (context) => SwapCubit()
            ..getUserData()
            ..getCategoryData()
            ..getAdsData()
            ..getMyAdsData(AppSession.userId)
            ..getFavoritesData()
            ..getNotificationsData()
            ..getSwapRequestsData(),
        ),
      ],
      child: BlocBuilder<AppPreferencesCubit, AppPreferencesState>(
        builder: (context, preferences) {
          SystemChrome.setPreferredOrientations([
            DeviceOrientation.portraitUp,
            DeviceOrientation.portraitDown,
          ]);
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (context) =>
                AppLocalizations.of(context)!.appTitle,
            themeMode: preferences.themeMode,
            theme: ThemingManager.light,
            darkTheme: ThemingManager.dark,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            locale: preferences.locale,
            routes: {
              OnboardingView.routeName: (_) => const OnboardingView(),
              SplashView.routeName: (_) => const SplashView(),
              SplashGateView.routeName: (_) => const SplashGateView(),
              WelcomeView.routeName: (_) => const WelcomeView(),
              SignInView.routeName: (_) => const SignInView(),
              SignUpView.routeName: (_) => const SignUpView(),
              ForgotPasswordView.routeName: (_) => const ForgotPasswordView(),
              EmailVerifyView.routeName: (_) => const EmailVerifyView(),
              HomeView.routeName: (_) => const HomeView(),
              LayoutView.routeName: (_) => const LayoutView(),
              NotificationsView.routeName: (_) => const NotificationsView(),
              MyAdsView.routeName: (_) => const MyAdsView(),
              ProfileView.routeName: (_) => const ProfileView(),
              ProductView.routeName: (_) => const ProductView(),
              AdsView.routeName: (_) => const AdsView(),
              AdDetailsView.routeName: (_) => const AdDetailsView(),
              AdImageView.routeName: (_) => const AdImageView(),
              AddAdView.routeName: (_) => const AddAdView(),
              AdsSearchView.routeName: (_) => const AdsSearchView(),
              FavoritesView.routeName: (_) => const FavoritesView(),
              SwapRequestsView.routeName: (_) => const SwapRequestsView(),
              EditAdView.routeName: (_) => const EditAdView(),
            },
            initialRoute: SplashView.routeName,
          );
        },
      ),
    );
  }
}
