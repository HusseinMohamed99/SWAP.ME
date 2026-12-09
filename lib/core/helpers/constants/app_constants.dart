/// App-wide constants, grouped by topic.
///
/// Every constant documents its consumer and why the value is what it
/// is. No logic and no mutable state live here (session state is in
/// `AppSession`).
abstract final class AppConstants {
  /// Firestore collection of user documents.
  /// Consumed by: sign-up (create) and SwapCubit (read profile).
  static const String usersCollection = 'users';

  /// Firestore collection of top-level categories, each with a
  /// [productsSubcollection] subcollection.
  /// Consumed by: SwapCubit category/product loading.
  static const String categoriesCollection = 'categoryMain';

  /// Subcollection of products inside a category document.
  /// Consumed by: SwapCubit product loading and add-ad dropdowns.
  static const String productsSubcollection = 'product';

  /// Firestore collection of swap ads.
  /// Consumed by: SwapCubit ads loading/creation.
  static const String adsCollection = 'ADS';

  /// Subcollection of a user's favorite ads:
  /// `users/{uid}/favorites/{adId}` (ad snapshot). Owner-only.
  /// Consumed by: SwapCubit favorites loading/toggling.
  static const String favoritesSubcollection = 'favorites';

  /// Subcollection of a user's in-app notifications:
  /// `users/{uid}/notifications/{id}`. Owner reads/marks read.
  /// Consumed by: SwapCubit notifications loading.
  static const String notificationsSubcollection = 'notifications';

  /// Firestore collection of swap requests between two users.
  /// Consumed by: SwapCubit swap-request loading/sending/responding.
  static const String swapRequestsCollection = 'swapRequests';

  /// Cloudinary cloud/preset for ad and profile images live in
  /// `CloudinaryImageService` (unsigned preset, no secret in app).

  /// Cache key for the signed-in user's id.
  /// Consumed by: bootstrap, sign-in/sign-up, splash gate, logout.
  static const String userIdCacheKey = 'uId';

  /// Cache key for the chosen language code ('ar'/'en').
  /// Consumed by: AppPreferencesCubit.
  static const String languageCacheKey = 'language_code';

  /// Cache key for the chosen theme mode ('light'/'dark'/'system').
  /// Consumed by: AppPreferencesCubit.
  static const String themeCacheKey = 'theme_mode';

  /// Current release version. Must match `version:` in pubspec.yaml
  /// (2.0.0+2); consumed by the Remote Config version gate and the
  /// Sentry release tag. No package_info dependency by design.
  static const String appVersion = '2.0.0';

  /// Current build number, the `+2` in pubspec's 2.0.0+2.
  static const String appBuildNumber = '2';

  /// Default language: the app is Arabic-first.
  /// Consumed by: AppPreferencesCubit initial state.
  static const String defaultLanguageCode = 'ar';
}
