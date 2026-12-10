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

  /// Firestore collection of swap chats: `chats/{swapRequestId}` with
  /// a [chatMessagesSubcollection] subcollection. Parties only.
  /// Consumed by: SwapCubit chat loading/sending.
  static const String chatsCollection = 'chats';

  /// Subcollection of messages inside a chat document.
  /// Consumed by: SwapCubit chat loading/sending.
  static const String chatMessagesSubcollection = 'messages';

  /// Public-read collection of finished swaps:
  /// `completedSwaps/{swapRequestId}`. Successful-swap history and
  /// counts for profiles and ad pages.
  /// Consumed by: SwapCubit completion and user stats.
  static const String completedSwapsCollection = 'completedSwaps';

  /// Public-read collection of star ratings:
  /// `ratings/{swapRequestId}_{raterId}` (one per party per swap).
  /// Consumed by: SwapCubit rating submission and user stats.
  static const String ratingsCollection = 'ratings';

  /// Firestore collection of user reports (phase C):
  /// `reports/{reporterId}_{targetType}_{targetId}`, create-once by
  /// the reporter, readable/updatable only by the admin account.
  /// Consumed by: SwapCubit report submission + admin panel.
  static const String reportsCollection = 'reports';

  /// Subcollection of users I blocked (phase C):
  /// `users/{uid}/blocked/{blockedUid}`. Owner-only; the rules also
  /// refuse swap requests between two users when either blocked the
  /// other. Consumed by: SwapCubit blocking.
  static const String blockedSubcollection = 'blocked';

  /// Subcollection of a user's saved searches (phase D):
  /// `users/{uid}/savedSearches/{id}`. Owner-only.
  /// Consumed by: SwapCubit saved-search loading/saving/alerts.
  static const String savedSearchesSubcollection = 'savedSearches';

  /// Cloudinary cloud/preset for ad and profile images live in
  /// `CloudinaryImageService` (unsigned preset, no secret in app).

  /// Cache key for the signed-in user's id.
  /// Consumed by: bootstrap, sign-in/sign-up, splash gate, logout.
  static const String userIdCacheKey = 'uId';

  /// Cache key for the local recent-search history (string list,
  /// newest first, max 10). Consumed by SwapCubit search.
  static const String searchHistoryCacheKey = 'search_history';

  /// Cache key for locally recently-viewed ad ids (string list,
  /// newest first, max 20). Consumed by SwapCubit + home.
  static const String recentlyViewedCacheKey = 'recently_viewed_ads';

  /// Cache key for the local add-ad draft (JSON string).
  /// Consumed by SwapCubit draft save/restore.
  static const String adDraftCacheKey = 'ad_draft';

  /// Cache key for the chosen language code ('ar'/'en').
  /// Consumed by: AppPreferencesCubit.
  static const String languageCacheKey = 'language_code';

  /// Cache key for the chosen theme mode ('light'/'dark'/'system').
  /// Consumed by: AppPreferencesCubit.
  static const String themeCacheKey = 'theme_mode';

  /// Current release version. Must match `version:` in pubspec.yaml
  /// (2.1.0+3); consumed by the Remote Config version gate and the
  /// Sentry release tag. No package_info dependency by design.
  static const String appVersion = '2.1.0';

  /// Current build number, the `+3` in pubspec's 2.1.0+3.
  static const String appBuildNumber = '3';

  /// Default language: the app is Arabic-first.
  /// Consumed by: AppPreferencesCubit initial state.
  static const String defaultLanguageCode = 'ar';
}
