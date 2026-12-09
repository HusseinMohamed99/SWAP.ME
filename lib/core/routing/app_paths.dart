/// Central route paths (kebab-case).
///
/// Views expose `routeName = AppPaths.x` and navigation call sites
/// use the view's routeName, so path strings exist exactly once.
abstract final class AppPaths {
  static const String splash = 'splash';
  static const String splashGate = 'splash-gate';
  static const String onboarding = 'onboarding';
  static const String welcome = 'welcome';
  static const String signIn = 'sign-in';
  static const String signUp = 'sign-up';
  static const String forgotPassword = 'forgot-password';
  static const String emailVerify = 'email-verify';
  static const String layout = 'layout';
  static const String home = 'home';
  static const String products = 'products';
  static const String ads = 'ads';
  static const String adDetails = 'ad-details';
  static const String adImage = 'ad-image';
  static const String addAd = 'add-ad';
  static const String myAds = 'my-ads';
  static const String notifications = 'notifications';
  static const String profile = 'profile';
  static const String adsSearch = 'ads-search';
  static const String favorites = 'favorites';
  static const String swapRequests = 'swap-requests';
  static const String editAd = 'edit-ad';
  static const String chats = 'chats';
  static const String chat = 'chat';
  static const String blockedUsers = 'blocked-users';
  static const String admin = 'admin';
  static const String matches = 'matches';
  static const String savedSearches = 'saved-searches';
  static const String adById = 'ad-by-id';
}
