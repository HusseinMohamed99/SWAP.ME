import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sentry_flutter/sentry_flutter.dart';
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
import 'package:swap_me/features/chat/presentation/views/chats_view.dart';
import 'package:swap_me/features/chat/presentation/views/chat_view.dart';
import 'package:swap_me/features/moderation/presentation/views/blocked_users_view.dart';
import 'package:swap_me/features/admin/presentation/views/admin_view.dart';
import 'package:swap_me/features/notifications/presentation/views/notifications_view.dart';
import 'package:swap_me/features/matching/presentation/views/matches_view.dart';
import 'package:swap_me/features/ads/presentation/views/saved_searches_view.dart';
import 'package:swap_me/core/notifications/push_payload.dart';
import 'package:swap_me/core/deep_link/ad_link.dart';
import 'package:swap_me/features/ads/presentation/views/ad_by_id_view.dart';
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
import 'package:swap_me/core/remote_config/app_version_gate.dart';
import 'package:swap_me/core/remote_config/remote_config_service.dart';
import 'package:swap_me/core/remote_config/startup_gate.dart';

/// Sentry DSN, injected at build time only:
/// `flutter build apk --dart-define=SENTRY_DSN=...`.
/// Empty (the default) disables Sentry quietly; no DSN ever lives
/// in the repo.
const String _sentryDsn = String.fromEnvironment('SENTRY_DSN');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (_sentryDsn.isEmpty) {
    await _bootstrap();
    return;
  }
  await SentryFlutter.init(
    (options) {
      options.dsn = _sentryDsn;
      options.release =
          'baddilha@${AppConstants.appVersion}+${AppConstants.appBuildNumber}';
      options.tracesSampleRate = 0.2;
      options.sendDefaultPii = false;
    },
    // SentryFlutter wraps appRunner in a guarded zone and hooks
    // FlutterError, so framework and async errors are captured.
    appRunner: _bootstrap,
  );
}

Future<void> _bootstrap() async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Offline-first reads: explicit persistence with a bounded
  // cache. On web, persistence needs a separate opt-in flow and
  // multi-tab handling, so it stays off there rather than
  // breaking startup; mobile/desktop get the offline cache.
  if (!kIsWeb) {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: 40 * 1024 * 1024,
    );
  }
  await CachingHelper.init();

  AppSession.userId = CachingHelper.getString(AppConstants.userIdCacheKey);
  Bloc.observer = AppBlocObserver();

  // Remote Config gate: short timeout, fail-open on any error, so
  // startup is never blocked by the network or an unpublished
  // console template.
  final gateValues = await RemoteConfigService.fetchGateValues();
  final decision = evaluateGate(
    currentVersion: AppConstants.appVersion,
    values: gateValues,
  );

  // Phase E cold-start deep link (`baddilha://ad/<id>`): park the
  // ad id until the shell is on screen (LayoutView consumes it),
  // so splash/auth flow is never bypassed.
  DeepLinkInbox.pendingAdId = _deepLinkAdId(
    WidgetsBinding.instance.platformDispatcher.defaultRouteName,
  );

  runApp(MyApp(gateDecision: decision));
}

/// Extracts an ad id from a platform route name, but only when it
/// really looks like a link/path — plain in-app route names such
/// as `splash` must never be mistaken for an ad id.
String? _deepLinkAdId(String? routeName) {
  if (routeName == null) return null;
  final looksLikeLink = routeName.contains('://') ||
      routeName.startsWith('/') ||
      routeName.contains('?') ||
      routeName.contains('#') ||
      routeName.startsWith('ad/');
  if (!looksLikeLink) return null;
  return AdLink.parseAdId(routeName);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.gateDecision});

  final GateDecision gateDecision;

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AppPreferencesCubit()),
        BlocProvider(
          create: (context) => SwapCubit()
            ..onPushTap = _handlePushTap
            ..getUserData()
            ..getCategoryData()
            ..getAdsData()
            ..getMyAdsData(AppSession.userId)
            ..getFavoritesData()
            ..getNotificationsData()
            ..getSwapRequestsData()
            ..getChatsData()
            ..getBlockedData()
            ..getSavedSearchesData()
            ..ensurePushRegistration(),
        ),
      ],
      child: BlocBuilder<AppPreferencesCubit, AppPreferencesState>(
        builder: (context, preferences) {
          SystemChrome.setPreferredOrientations([
            DeviceOrientation.portraitUp,
            DeviceOrientation.portraitDown,
          ]);
          return MaterialApp(
            navigatorKey: MyApp.navigatorKey,
            builder: (context, child) => StartupGate(
              decision: gateDecision,
              navigatorKey: MyApp.navigatorKey,
              child: child ?? const SizedBox.shrink(),
            ),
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
              ChatsView.routeName: (_) => const ChatsView(),
              ChatView.routeName: (_) => const ChatView(),
              BlockedUsersView.routeName: (_) => const BlockedUsersView(),
              AdminView.routeName: (_) => const AdminView(),
              MatchesView.routeName: (_) => const MatchesView(),
              SavedSearchesView.routeName: (_) => const SavedSearchesView(),
              AdByIdView.routeName: (_) => const AdByIdView(),
            },
            // Phase E warm-start deep links: Flutter's built-in
            // deep linking pushes the link path as a route name
            // (`/ad/<id>`); anything else unknown lands on splash
            // instead of crashing.
            onGenerateRoute: (settings) {
              final adId = _deepLinkAdId(settings.name);
              if (adId == null) return null;
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => AdByIdView(adId: adId),
              );
            },
            onUnknownRoute: (settings) => MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const SplashView(),
            ),
            initialRoute: SplashView.routeName,
          );
        },
      ),
    );
  }
}

/// Routes a push/local-notification tap to the right screen.
/// Chat payloads open the conversation when the request is loaded
/// and accepted/completed; otherwise the requests list. Match and
/// saved-search payloads open their screens; anything else lands
/// on the in-app notifications tab content.
void _handlePushTap(PushPayload payload) {
  final navigator = MyApp.navigatorKey.currentState;
  final context = MyApp.navigatorKey.currentContext;
  if (navigator == null || context == null) return;
  switch (payload.destination) {
    case PushDestination.chat:
      final cubit = SwapCubit.get(context);
      for (final request in [
        ...cubit.incomingSwapRequests,
        ...cubit.outgoingSwapRequests,
      ]) {
        if ((request.id == payload.swapRequestId ||
                request.id == payload.chatId) &&
            (request.isAccepted || request.isCompleted)) {
          navigator.pushNamed(ChatView.routeName, arguments: request);
          return;
        }
      }
      navigator.pushNamed(ChatsView.routeName);
    case PushDestination.swapRequests:
      navigator.pushNamed(SwapRequestsView.routeName);
    case PushDestination.matches:
      navigator.pushNamed(MatchesView.routeName);
    case PushDestination.savedSearches:
      navigator.pushNamed(SavedSearchesView.routeName);
    case PushDestination.notifications:
      navigator.pushNamed(NotificationsView.routeName);
  }
}
