import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/catalog/data/model/category_model.dart';
import 'package:swap_me/features/catalog/data/model/product_model.dart';
import 'package:swap_me/features/auth/data/model/user_model.dart';
import 'package:swap_me/features/ads/data/ad_options.dart';
import 'package:swap_me/features/ads/data/ads_filter.dart';
import 'package:swap_me/features/ads/data/ad_lifecycle.dart';
import 'package:swap_me/features/ads/data/discovery.dart';
import 'package:swap_me/features/notifications/data/model/notification_model.dart';
import 'package:swap_me/features/swap_requests/data/model/swap_request_model.dart';
import 'package:swap_me/features/chat/data/model/chat_models.dart';
import 'package:swap_me/features/ratings/data/model/rating_models.dart';
import 'package:swap_me/features/moderation/data/model/moderation_models.dart';
import 'package:swap_me/features/catalog/presentation/views/home_view.dart';
import 'package:swap_me/features/ads/presentation/views/my_ads_view.dart';
import 'package:swap_me/features/notifications/presentation/views/notifications_view.dart';
import 'package:swap_me/features/profile/presentation/views/profile_view.dart';
import 'package:swap_me/core/helpers/constants/app_constants.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/core/helpers/extensions/string_x.dart';
import 'package:swap_me/core/logs/app_logs.dart';
import 'package:swap_me/core/network/api_result.dart';
import 'package:swap_me/core/network/cloudinary_image_service.dart';
import 'package:swap_me/features/ads/data/model/ad_image_item.dart';
import 'package:swap_me/core/auth/app_session.dart';
import 'package:swap_me/core/notifications/push_notification_service.dart';
import 'package:swap_me/core/notifications/push_payload.dart';
import 'package:swap_me/features/ads/data/saved_search_model.dart';
import 'package:swap_me/features/matching/data/smart_matching.dart';
import 'package:swap_me/features/matching/data/triple_swap.dart';
import 'package:swap_me/features/notifications/data/notification_preferences.dart';
import 'package:swap_me/features/profile/data/account_deletion.dart';
import 'package:swap_me/core/caching/caching_helper.dart';

class SwapCubit extends Cubit<SwapStates> {
  SwapCubit({CloudinaryImageService? imageService})
      : _imageService = imageService ?? CloudinaryImageService(),
        super(SwapInitialState());

  final CloudinaryImageService _imageService;

  static SwapCubit get(BuildContext context) => BlocProvider.of(context);

  int currentIndex = 0;

  List<Widget> screens = [
    const HomeView(),
    const NotificationsView(),
    const MyAdsView(),
    const ProfileView(),
  ];

  void changeBottomNav(int index) {
    currentIndex = index;
    if (index == 0) {
      getCategoryData();
      getMyAdsData(userModel?.uId ?? AppSession.userId);
    }
    if (index == 1) {
      getNotificationsData();
    }
    if (index == 2) {
      getMyAdsData(userModel?.uId ?? AppSession.userId);
      // Incoming-request counts for the per-ad stats row.
      getSwapRequestsData();
    }
    if (index == 3) {
      getUserData();
      getFavoritesData();
      getBlockedData();
      getSavedSearchesData();
      getChatsData();
      loadUserStats(AppSession.userId);
    }
    emit(ChangeBottomNavBarState());
  }

  UserModel? userModel;

  void getUserData() {
    final id = AppSession.userId;
    if (id == null || id.isEmpty) {
      emit(GetUserDataErrorState('No signed-in user'));
      return;
    }
    emit(GetUserDataLoadingState());
    FirebaseFirestore.instance
        .collection(AppConstants.usersCollection)
        .doc(id)
        .get()
        .then((value) {
      final data = value.data();
      if (data == null) {
        emit(GetUserDataErrorState('User document not found'));
        return;
      }
      userModel = UserModel.fromFireStore(data);
      emit(GetUserDataSuccessState());
      // Phase D: register this device for push (permission + token)
      // and load saved searches now that we know who is signed in.
      ensurePushRegistration();
      getSavedSearchesData();
    }).catchError((Object error) {
      AppLogs.error('operation failed', error);
      emit(GetUserDataErrorState(error.toString()));
    });
  }

  bool isPassword = true;

  void showPassword() {
    isPassword = !isPassword;
    emit(ShowPasswordState());
  }

  List<CategoryMainModel> category = [];
  bool categoriesLoading = false;
  String? categoriesError;

  Future<void> getCategoryData() async {
    categoriesLoading = true;
    categoriesError = null;
    final result = await safeCall(
      () => FirebaseFirestore.instance
          .collection(AppConstants.categoriesCollection)
          .get(),
    );
    categoriesLoading = false;
    result.when(
      success: (value) {
        category = value.docs
            .map(
              (element) => CategoryMainModel.fromFireStore({
                ...element.data(),
                // Fall back to the document id when stored cId is absent.
                'cId': element.data()['cId'] ?? element.id,
              }),
            )
            .toList();
        emit(GetCategoryDataSuccessState());
      },
      failure: (error) {
        categoriesError = error.message;
        emit(GetCategoryDataErrorState(error.message));
      },
    );
  }

  /// All products across categories, used by the add-ad dropdowns.
  List<ProductModel> newProduct = [];

  void getDataPro() {
    FirebaseFirestore.instance
        .collectionGroup(AppConstants.productsSubcollection)
        .get()
        .then((value) {
      newProduct = value.docs
          .map(
            (element) => ProductModel.fromFireStore({
              ...element.data(),
              'pId': element.data()['pId'] ?? element.id,
            }),
          )
          .toList();
      emit(GetDataProSuccessState());
    }).catchError((Object error) {
      AppLogs.error('operation failed', error);
      emit(GetDataProErrorState(error.toString()));
    });
  }

  /// Products inside one category.
  List<ProductModel> productModel = [];

  void getProductData(String? cId) {
    if (cId.isNullOrEmpty) {
      productModel = [];
      emit(GetProductDataSuccessState());
      return;
    }
    emit(GetProductDataLoadingState());
    FirebaseFirestore.instance
        .collection(AppConstants.categoriesCollection)
        .doc(cId)
        .collection(AppConstants.productsSubcollection)
        .get()
        .then((value) {
      productModel = value.docs
          .map(
            (element) => ProductModel.fromFireStore({
              ...element.data(),
              'pId': element.data()['pId'] ?? element.id,
            }),
          )
          .toList();
      emit(GetProductDataSuccessState());
    }).catchError((Object error) {
      AppLogs.error('operation failed', error);
      emit(GetProductDataErrorState(error.toString()));
    });
  }

  CategoryMainModel? categoryMainModel;

  void getData(String? cId) {
    if (cId.isNullOrEmpty) {
      emit(GetDataErrorState('No category selected'));
      return;
    }
    emit(GetDataLoadingState());
    FirebaseFirestore.instance
        .collection(AppConstants.categoriesCollection)
        .doc(cId)
        .get()
        .then((value) {
      final data = value.data();
      if (data == null) {
        emit(GetDataErrorState('Category not found'));
        return;
      }
      categoryMainModel = CategoryMainModel.fromFireStore(data);
      emit(GetDataSuccessState());
    }).catchError((Object error) {
      AppLogs.error('operation failed', error);
      emit(GetDataErrorState(error.toString()));
    });
  }

  List<AdsModel> ads = [];
  bool adsLoading = false;
  String? adsError;

  Future<void> getAdsData() async {
    adsLoading = true;
    adsError = null;
    final result = await safeCall(
      () => FirebaseFirestore.instance
          .collection(AppConstants.adsCollection)
          .get(),
    );
    adsLoading = false;
    result.when(
      success: (value) {
        ads = value.docs
            .map(
              (element) => AdsModel.fromFireStore({
                ...element.data(),
                'adId': element.id,
              }),
            )
            .toList();
        _adsLoaded = true;
        emit(GetAdsDataSuccessState());
        checkDiscoveryAlerts();
      },
      failure: (error) {
        adsError = error.message;
        emit(GetAdsDataErrorState(error.message));
      },
    );
  }

  /// Ads whose product matches the product the user opened.
  List<AdsModel> adsNewModel = [];

  /// City filter for the product ads list (null = all cities).
  String? adsListCityFilter;

  /// Ads allowed in public lists for me: hidden ads (unless mine or
  /// I am the admin) and blocked owners' ads are filtered out here,
  /// at read time, so blocking/unblocking applies instantly.
  List<AdsModel> get visibleAds => AdVisibility.visibleAds(
        ads,
        viewerId: AppSession.userId,
        blockedIds: blockedIds,
        viewerIsAdmin: isAdmin,
      );

  List<AdsModel> get visibleAdsNewModel => AdVisibility.visibleAds(
        adsNewModel,
        viewerId: AppSession.userId,
        blockedIds: blockedIds,
        viewerIsAdmin: isAdmin,
      );

  List<AdsModel> get filteredAdsNewModel =>
      AdsFilter.filter(visibleAdsNewModel, cityId: adsListCityFilter);

  List<String> get adsListFilterCities =>
      AdsFilter.citiesOf(visibleAdsNewModel);

  void setAdsListCityFilter(String? cityId) {
    adsListCityFilter = cityId;
    emit(AdsSearchChangedState());
  }

  void getADSData(String? productName) {
    adsListCityFilter = null;
    if (productName.isNullOrEmpty) {
      adsNewModel = [];
      emit(GetAdsDataSuccessState());
      return;
    }
    FirebaseFirestore.instance
        .collection(AppConstants.adsCollection)
        .where('productName', isEqualTo: productName)
        .get()
        .then((value) {
      adsNewModel = value.docs
          .map(
            (element) => AdsModel.fromFireStore({
              ...element.data(),
              'adId': element.id,
            }),
          )
          .toList();
      emit(GetAdsDataSuccessState());
    }).catchError((Object error) {
      AppLogs.error('operation failed', error);
      emit(GetAdsDataErrorState(error.toString()));
    });
  }

  List<AdsModel> userAds = [];

  void getMyAdsData(String? userID) {
    if (userID.isNullOrEmpty) {
      userAds = [];
      emit(GetMyAdsDataSuccessState());
      return;
    }
    FirebaseFirestore.instance
        .collection(AppConstants.adsCollection)
        .where('iD', isEqualTo: userID)
        .get()
        .then((value) {
      userAds = value.docs
          .map(
            (element) => AdsModel.fromFireStore({
              ...element.data(),
              'adId': element.id,
            }),
          )
          .toList();
      _myAdsLoaded = true;
      emit(GetMyAdsDataSuccessState());
      checkDiscoveryAlerts();
    }).catchError((Object error) {
      AppLogs.error('operation failed', error);
      emit(GetMyAdsDataErrorState(error.toString()));
    });
  }

  final picker = ImagePicker();

  /// True while ad photos upload to Cloudinary (publish/edit), with
  /// [imagesUploadedCount]/[imagesUploadTotal] for the progress label.
  bool adImagesUploading = false;
  int imagesUploadedCount = 0;
  int imagesUploadTotal = 0;
  bool profileImageUploading = false;

  /// Picks up to [remaining] photos from the gallery (compressed
  /// enough for upload, format kept). Empty when cancelled.
  Future<List<XFile>> pickAdImages(int remaining) async {
    if (remaining <= 0) return [];
    final picked = await picker.pickMultiImage(
      limit: remaining,
      maxWidth: 1600,
      imageQuality: 85,
    );
    return picked.take(remaining).toList();
  }

  /// Uploads the picked items in [items] in order and returns the
  /// final URL list in the same order (existing URLs pass through).
  /// All-or-nothing: any failure throws and nothing is saved.
  Future<List<String>> _resolveImageUrls(List<AdImageItem> items) async {
    final pickedCount = items.where((item) => !item.isExisting).length;
    imagesUploadedCount = 0;
    imagesUploadTotal = pickedCount;
    adImagesUploading = pickedCount > 0;
    if (adImagesUploading) {
      emit(AdImagesUploadProgressState(0, pickedCount));
    }
    try {
      final urls = <String>[];
      for (final item in items) {
        if (item.isExisting) {
          urls.add(item.existingUrl!);
        } else {
          urls.add(await _imageService.upload(item.pickedFile!));
          imagesUploadedCount++;
          emit(
            AdImagesUploadProgressState(imagesUploadedCount, imagesUploadTotal),
          );
        }
      }
      return urls;
    } finally {
      adImagesUploading = false;
    }
  }

  /// Publishes an ad with 1..6 photos: uploads every photo to
  /// Cloudinary first, then writes the ad document with the ordered
  /// `images` list (and `image` = first, for older readers). If any
  /// upload fails the ad is NOT created and the error is surfaced.
  Future<bool> publishAd({
    required String name,
    required String desc,
    required String categoryName,
    required String productName,
    String swapCategoryName = '',
    String swapProductName = '',
    required String dateTime,
    required List<AdImageItem> imageItems,
    required String cityId,
    String area = '',
    double? latitude,
    double? longitude,
    required String condition,
    required String cashDifferenceMode,
    double? cashDifferenceAmount,
  }) async {
    final owner = userModel;
    if (owner == null ||
        name.trim().isEmpty ||
        name.trim().length > 200 ||
        desc.trim().length > 5000 ||
        imageItems.isEmpty ||
        imageItems.length > CloudinaryImageService.maxImagesPerAd ||
        !AdOptions.isValidCityId(cityId) ||
        !AdOptions.isValidCondition(condition) ||
        !AdOptions.isValidCashDifferenceMode(cashDifferenceMode) ||
        ((latitude == null) != (longitude == null)) ||
        (latitude != null &&
            !AdOptions.hasValidCoordinates(latitude, longitude))) {
      emit(CreateAdsErrorState('Invalid ad or photos'));
      return false;
    }
    emit(CreateAdsLoadingState());
    try {
      // Phase C spam caps, checked against a fresh read of my ads
      // before any photo uploads. The error codes are mapped to
      // clear localized messages by the add-ad screen.
      final mine = await FirebaseFirestore.instance
          .collection(AppConstants.adsCollection)
          .where('iD', isEqualTo: owner.uId)
          .get();
      final myAds = mine.docs
          .map(
            (element) =>
                AdsModel.fromFireStore({...element.data(), 'adId': element.id}),
          )
          .toList();
      userAds = myAds;
      switch (SpamLimits.evaluate(myAds, DateTime.now())) {
        case SpamLimitResult.activeLimitReached:
          emit(CreateAdsErrorState('spam_active_limit'));
          return false;
        case SpamLimitResult.dailyLimitReached:
          emit(CreateAdsErrorState('spam_daily_limit'));
          return false;
        case SpamLimitResult.ok:
          break;
      }
      final urls = await _resolveImageUrls(imageItems);
      final docRef = FirebaseFirestore.instance
          .collection(AppConstants.adsCollection)
          .doc();
      final model = AdsModel(
        adId: docRef.id,
        iD: owner.uId,
        image: urls.first,
        images: urls,
        name: name.trim(),
        desc: desc.trim(),
        categoryName: categoryName,
        productName: productName,
        swapCategoryName: swapCategoryName,
        swapProductName: swapProductName,
        dateTime: dateTime,
        cityId: cityId,
        area: area.trim(),
        latitude: latitude,
        longitude: longitude,
        condition: condition,
        cashDifferenceMode: cashDifferenceMode,
        cashDifferenceAmount: cashDifferenceMode == AdOptions.cashAllowed
            ? cashDifferenceAmount
            : null,
        expiresAt: AdExpiry.expiryFrom(
          DateTime.tryParse(dateTime) ?? DateTime.now(),
        ).toIso8601String(),
      );
      await docRef.set(model.toFireStore());
      await clearAdDraft();
      emit(CreateAdsSuccessState());
      getMyAdsData(owner.uId);
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      emit(CreateAdsErrorState(error.toString()));
      return false;
    }
  }

  // ---- Phase 3: profile, search/filter, favorites, notifications ----

  bool profileSaving = false;

  /// Saves the edited name/phone to `users/{uid}` and refreshes the
  /// in-memory profile. Email is identity, not editable here.
  Future<void> updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
  }) async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty) {
      emit(UpdateProfileErrorState('No signed-in user'));
      return;
    }
    profileSaving = true;
    emit(UpdateProfileLoadingState());
    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(id)
          .update({
        'firstName': firstName.trim(),
        'lastName': lastName.trim(),
        'phone': phone.trim(),
      });
      final current = userModel;
      if (current != null) {
        current.firstName = firstName.trim();
        current.lastName = lastName.trim();
        current.phone = phone.trim();
      }
      profileSaving = false;
      emit(UpdateProfileSuccessState());
    } catch (error) {
      AppLogs.error('operation failed', error);
      profileSaving = false;
      emit(UpdateProfileErrorState(error.toString()));
    }
  }

  /// Picks a new profile photo, uploads it to Cloudinary and saves
  /// the URL on `users/{uid}`. Cancelled pick is a silent no-op.
  Future<bool> updateProfileImage() async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty) {
      emit(UpdateProfileImageErrorState('No signed-in user'));
      return false;
    }
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (picked == null) return false;
    profileImageUploading = true;
    emit(UpdateProfileImageLoadingState());
    try {
      final url = await _imageService.upload(picked);
      await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(id)
          .update({'image': url});
      userModel?.image = url;
      profileImageUploading = false;
      emit(UpdateProfileImageSuccessState());
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      profileImageUploading = false;
      emit(UpdateProfileImageErrorState(error.toString()));
      return false;
    }
  }

  /// Ads search text and filters (null filter = all).
  String adsSearchQuery = '';
  String? adsCategoryFilter;
  String? adsCityFilter;
  String? adsConditionFilter;
  String? adsCashFilter;

  /// Current ads ordering in search (newest by default).
  AdsSort adsSort = AdsSort.newest;

  List<AdsModel> get filteredAds => AdsFilter.filter(
        visibleAds,
        query: adsSearchQuery,
        categoryName: adsCategoryFilter,
        cityId: adsCityFilter,
        condition: adsConditionFilter,
        cashDifferenceMode: adsCashFilter,
        sort: adsSort,
      );

  void setAdsSort(AdsSort sort) {
    adsSort = sort;
    emit(AdsSortChangedState());
  }

  List<String>? _searchHistory;

  /// Local recent searches, newest first (max 10), loaded lazily
  /// from cache so constructing the cubit never depends on
  /// bootstrap order.
  List<String> get searchHistory => _searchHistory ??=
      List.of(CachingHelper.getStringList(AppConstants.searchHistoryCacheKey));

  /// Records a submitted search / chosen result in the local
  /// history. Empty queries are ignored.
  Future<void> recordSearchQuery(String query) async {
    if (query.trim().isEmpty) return;
    final updated = SearchHistoryLogic.add(searchHistory, query);
    _searchHistory = updated;
    await CachingHelper.saveStringList(
      AppConstants.searchHistoryCacheKey,
      updated,
    );
    emit(SearchHistoryChangedState());
  }

  Future<void> clearSearchHistory() async {
    _searchHistory = [];
    await CachingHelper.remove(AppConstants.searchHistoryCacheKey);
    emit(SearchHistoryChangedState());
  }

  List<String>? _recentlyViewedIds;

  /// Locally recently-viewed ad ids, newest first (max 20).
  List<String> get recentlyViewedIds => _recentlyViewedIds ??= List.of(
        CachingHelper.getStringList(AppConstants.recentlyViewedCacheKey),
      );

  /// Recently-viewed ads that are among the loaded visible ads,
  /// most recent first. Empty until ads load / something is viewed.
  List<AdsModel> get recentlyViewedAds =>
      RecentlyViewedLogic.resolve(recentlyViewedIds, visibleAds);

  /// Records opening an ad's details locally (any ad, including
  /// my own — this is a personal shortcut, not a public counter).
  Future<void> recordRecentlyViewed(AdsModel ad) async {
    if (ad.adId.isEmpty) return;
    final updated = RecentlyViewedLogic.add(recentlyViewedIds, ad.adId);
    _recentlyViewedIds = updated;
    await CachingHelper.saveStringList(
      AppConstants.recentlyViewedCacheKey,
      updated,
    );
    emit(RecentlyViewedChangedState());
  }

  List<String> get adsFilterCategories => AdsFilter.categoriesOf(visibleAds);

  List<String> get adsFilterCities => AdsFilter.citiesOf(visibleAds);

  List<String> get adsFilterConditions => AdsFilter.conditionsOf(visibleAds);

  void setAdsSearchQuery(String query) {
    adsSearchQuery = query;
    emit(AdsSearchChangedState());
  }

  void setAdsCategoryFilter(String? categoryName) {
    adsCategoryFilter = categoryName;
    emit(AdsSearchChangedState());
  }

  void setAdsCityFilter(String? cityId) {
    adsCityFilter = cityId;
    emit(AdsSearchChangedState());
  }

  void setAdsConditionFilter(String? condition) {
    adsConditionFilter = condition;
    emit(AdsSearchChangedState());
  }

  void setAdsCashFilter(String? cashDifferenceMode) {
    adsCashFilter = cashDifferenceMode;
    emit(AdsSearchChangedState());
  }

  /// Favorite ads (snapshots) and their ids, from
  /// `users/{uid}/favorites`.
  List<AdsModel> favorites = [];
  Set<String> favoriteIds = {};
  bool favoritesLoading = false;
  String? favoritesError;

  bool isFavorite(AdsModel ad) =>
      ad.adId.isNotEmpty && favoriteIds.contains(ad.adId);

  /// Favorites as shown: a blocked owner's (or admin-hidden) ad
  /// disappears here too, while the stored snapshot stays untouched
  /// so unblocking brings it back.
  List<AdsModel> get visibleFavorites => AdVisibility.visibleAds(
        favorites,
        viewerId: AppSession.userId,
        blockedIds: blockedIds,
        viewerIsAdmin: isAdmin,
      );

  Future<void> getFavoritesData() async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty) {
      favorites = [];
      favoriteIds = {};
      emit(GetFavoritesSuccessState());
      return;
    }
    favoritesLoading = true;
    favoritesError = null;
    emit(GetFavoritesLoadingState());
    try {
      final value = await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(id)
          .collection(AppConstants.favoritesSubcollection)
          .get();
      favorites = value.docs
          .map(
            (element) =>
                AdsModel.fromFireStore({...element.data(), 'adId': element.id}),
          )
          .toList();
      favoriteIds = favorites.map((ad) => ad.adId).toSet();
      favoritesLoading = false;
      emit(GetFavoritesSuccessState());
    } catch (error) {
      AppLogs.error('operation failed', error);
      favoritesLoading = false;
      favoritesError = error.toString();
      emit(GetFavoritesErrorState(error.toString()));
    }
  }

  /// Adds or removes [ad] from the signed-in user's favorites.
  /// Optimistic locally, rolled back if Firestore rejects the write.
  Future<void> toggleFavorite(AdsModel ad) async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty || ad.adId.isEmpty) {
      emit(ToggleFavoriteErrorState('No signed-in user or ad id'));
      return;
    }
    final wasFavorite = favoriteIds.contains(ad.adId);
    if (wasFavorite) {
      favoriteIds.remove(ad.adId);
      favorites.removeWhere((item) => item.adId == ad.adId);
    } else {
      favoriteIds.add(ad.adId);
      favorites = [ad, ...favorites];
    }
    emit(ToggleFavoriteSuccessState());
    try {
      final ref = FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(id)
          .collection(AppConstants.favoritesSubcollection)
          .doc(ad.adId);
      if (wasFavorite) {
        await ref.delete();
      } else {
        await ref.set(ad.toFavoriteFireStore());
      }
      // Best-effort favorites counter on the ad itself (other users
      // only; favoriting my own ad never inflates it). A counter
      // failure — e.g. rules not published yet, or removing a legacy
      // favorite counted before phase B — never undoes the favorite.
      if (ad.iD != id) {
        try {
          await FirebaseFirestore.instance
              .collection(AppConstants.adsCollection)
              .doc(ad.adId)
              .update({
            'favoritesCount': FieldValue.increment(wasFavorite ? -1 : 1),
          });
          _adjustAdCounterLocally(
            ad.adId,
            favoritesDelta: wasFavorite ? -1 : 1,
          );
        } catch (error) {
          AppLogs.error('favorites counter update failed', error);
        }
      }
    } catch (error) {
      AppLogs.error('operation failed', error);
      if (wasFavorite) {
        favoriteIds.add(ad.adId);
        favorites = [ad, ...favorites];
      } else {
        favoriteIds.remove(ad.adId);
        favorites.removeWhere((item) => item.adId == ad.adId);
      }
      emit(ToggleFavoriteErrorState(error.toString()));
    }
  }

  /// In-app notifications from `users/{uid}/notifications`,
  /// newest first (sorted locally so no composite index is needed).
  List<NotificationModel> notifications = [];
  bool notificationsLoading = false;
  String? notificationsError;

  int get unreadNotificationsCount =>
      notifications.where((item) => !item.isRead).length;

  Future<void> getNotificationsData() async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty) {
      notifications = [];
      emit(GetNotificationsSuccessState());
      return;
    }
    notificationsLoading = true;
    notificationsError = null;
    emit(GetNotificationsLoadingState());
    try {
      final value = await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(id)
          .collection(AppConstants.notificationsSubcollection)
          .get();
      notifications = value.docs
          .map(
            (element) =>
                NotificationModel.fromFireStore(element.id, element.data()),
          )
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      notificationsLoading = false;
      _notificationsLoaded = true;
      emit(GetNotificationsSuccessState());
    } catch (error) {
      AppLogs.error('operation failed', error);
      notificationsLoading = false;
      notificationsError = error.toString();
      emit(GetNotificationsErrorState(error.toString()));
    }
  }

  Future<void> markNotificationRead(NotificationModel item) async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty || item.isRead) return;
    notifications = notifications
        .map((n) => n.id == item.id ? n.copyWith(isRead: true) : n)
        .toList();
    emit(MarkNotificationReadState());
    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(id)
          .collection(AppConstants.notificationsSubcollection)
          .doc(item.id)
          .update({'isRead': true});
    } catch (error) {
      AppLogs.error('operation failed', error);
      notifications = notifications
          .map((n) => n.id == item.id ? n.copyWith(isRead: false) : n)
          .toList();
      emit(MarkNotificationReadState());
    }
  }

  Future<void> markAllNotificationsRead() async {
    for (final item in notifications.where((n) => !n.isRead).toList()) {
      await markNotificationRead(item);
    }
  }

  // ---- Phase 4: swap requests, ad status, edit/delete my ads ----

  /// Swap requests addressed to me and sent by me, newest first
  /// (sorted locally so no composite index is needed).
  List<SwapRequestModel> incomingSwapRequests = [];
  List<SwapRequestModel> outgoingSwapRequests = [];

  /// Phase E: every triple-swap leg I participate in, including the
  /// sibling leg I am not a direct party to (readable under the
  /// phase E rules), so chain state is honest for all three parties.
  List<SwapRequestModel> chainSwapRequests = [];
  bool swapRequestsLoading = false;
  String? swapRequestsError;
  bool swapRequestSending = false;
  String? swapRequestRespondingId;

  /// Requests as shown: anything from/to a user I blocked is hidden
  /// (the stored request itself is untouched).
  List<SwapRequestModel> get visibleIncomingSwapRequests => incomingSwapRequests
      .where((item) => !blockedIds.contains(item.senderId))
      .toList();

  List<SwapRequestModel> get visibleOutgoingSwapRequests => outgoingSwapRequests
      .where((item) => !blockedIds.contains(item.receiverId))
      .toList();

  int get pendingIncomingSwapRequestsCount =>
      visibleIncomingSwapRequests.where((item) => item.isPending).length;

  Future<void> getSwapRequestsData() async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty) {
      incomingSwapRequests = [];
      outgoingSwapRequests = [];
      chainSwapRequests = [];
      emit(GetSwapRequestsSuccessState());
      return;
    }
    swapRequestsLoading = true;
    swapRequestsError = null;
    emit(GetSwapRequestsLoadingState());
    try {
      final collection = FirebaseFirestore.instance.collection(
        AppConstants.swapRequestsCollection,
      );
      final incoming =
          await collection.where('receiverId', isEqualTo: id).get();
      final outgoing = await collection.where('senderId', isEqualTo: id).get();
      // Phase E chain legs where I am a participant (this also
      // returns the sibling leg between the initiator and the other
      // party, which the party queries above cannot see).
      // Until the phase E rules are published in the console this
      // query is refused; chain state then falls back to the party
      // legs above instead of breaking the whole requests load.
      try {
        final chainLegs = await collection
            .where('chainParticipantIds', arrayContains: id)
            .get();
        chainSwapRequests = chainLegs.docs
            .map(
              (element) => SwapRequestModel.fromFireStore(
                element.id,
                element.data(),
              ),
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } catch (error) {
        AppLogs.error('chain legs load failed', error);
        chainSwapRequests = [];
      }
      incomingSwapRequests = incoming.docs
          .map(
            (element) =>
                SwapRequestModel.fromFireStore(element.id, element.data()),
          )
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      outgoingSwapRequests = outgoing.docs
          .map(
            (element) =>
                SwapRequestModel.fromFireStore(element.id, element.data()),
          )
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      swapRequestsLoading = false;
      emit(GetSwapRequestsSuccessState());
      // Phase E: self-heal chain state (cancel a pending leg whose
      // sibling was rejected, mark ads of a fully-accepted chain).
      await _reconcileTripleChains();
      await getMyRatingsData();
      // Backfill the public record for any completed swap whose
      // record write failed at completion time.
      for (final request in [
        ...incomingSwapRequests,
        ...outgoingSwapRequests,
      ]) {
        if (request.isCompleted) {
          await _ensureCompletedSwapRecord(request);
        }
      }
    } catch (error) {
      AppLogs.error('operation failed', error);
      swapRequestsLoading = false;
      swapRequestsError = error.toString();
      emit(GetSwapRequestsErrorState(error.toString()));
    }
  }

  /// Sends a swap request offering [offeredAd] (mine) for
  /// [targetAd] (someone else's) and notifies the receiver in their
  /// in-app inbox. Own ads and already-swapped ads are refused here
  /// as well as in the UI and the Firestore rules.
  Future<bool> sendSwapRequest({
    required AdsModel targetAd,
    required AdsModel offeredAd,
    String message = '',
  }) async {
    final id = AppSession.userId;
    if (id == null ||
        id.isEmpty ||
        targetAd.adId.isEmpty ||
        offeredAd.adId.isEmpty ||
        targetAd.iD == id ||
        offeredAd.iD != id ||
        targetAd.isSwapped ||
        offeredAd.isSwapped ||
        targetAd.isHidden ||
        offeredAd.isHidden ||
        blockedIds.contains(targetAd.iD)) {
      emit(SendSwapRequestErrorState('Invalid swap request'));
      return false;
    }
    swapRequestSending = true;
    emit(SendSwapRequestLoadingState());
    try {
      final now = DateTime.now().toIso8601String();
      final ref = FirebaseFirestore.instance
          .collection(AppConstants.swapRequestsCollection)
          .doc();
      final request = SwapRequestModel(
        id: ref.id,
        senderId: id,
        receiverId: targetAd.iD,
        senderAdId: offeredAd.adId,
        receiverAdId: targetAd.adId,
        senderAdName: offeredAd.name,
        receiverAdName: targetAd.name,
        senderAdImage: offeredAd.image,
        receiverAdImage: targetAd.image,
        message: message.trim(),
        createdAt: now,
        updatedAt: now,
      );
      await ref.set(request.toFireStore());
      await _notifyUser(
        receiverId: targetAd.iD,
        senderId: id,
        type: 'swap_request',
        adId: targetAd.adId,
        title: 'طلب مقايضة جديد',
        body: 'عرض مقايضة «${offeredAd.name}» مقابل «${targetAd.name}»',
      );
      outgoingSwapRequests = [request, ...outgoingSwapRequests];
      swapRequestSending = false;
      emit(SendSwapRequestSuccessState());
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      swapRequestSending = false;
      emit(SendSwapRequestErrorState(error.toString()));
      return false;
    }
  }

  /// Accepts or rejects an incoming request, or cancels an outgoing
  /// one. Accepting marks both ads `swapped` (after the request
  /// itself is accepted, which is what the rules check) so no new
  /// requests can target them; rejecting/cancelling leaves both ads
  /// available. The other party is notified either way.
  Future<bool> respondSwapRequest(
    SwapRequestModel request,
    SwapRequestStatus next,
  ) async {
    final id = AppSession.userId;
    if (!request.canTransitionTo(next, id)) {
      emit(RespondSwapRequestErrorState('Invalid transition'));
      return false;
    }
    swapRequestRespondingId = request.id;
    emit(RespondSwapRequestLoadingState());
    try {
      final now = DateTime.now().toIso8601String();
      final firestore = FirebaseFirestore.instance;
      await firestore
          .collection(AppConstants.swapRequestsCollection)
          .doc(request.id)
          .update({'status': next.name, 'updatedAt': now});
      if (request.isChainLeg) {
        await _afterChainLegDecision(request, next, id!);
      } else if (next == SwapRequestStatus.accepted) {
        final batch = firestore.batch();
        for (final adId in [request.senderAdId, request.receiverAdId]) {
          batch.update(
            firestore.collection(AppConstants.adsCollection).doc(adId),
            {'status': 'swapped', 'swapRequestId': request.id},
          );
        }
        await batch.commit();
        _markAdsSwappedLocally(request);
        try {
          await ensureChatForRequest(
            request.copyWith(status: SwapRequestStatus.accepted),
          );
        } catch (error) {
          // The chat is created lazily when either party opens it.
          AppLogs.error('operation failed', error);
        }
      }
      final otherId =
          request.isIncomingFor(id) ? request.senderId : request.receiverId;
      final (title, body) = switch (next) {
        SwapRequestStatus.accepted => (
            'تم قبول طلب المقايضة',
            'مقايضة «${request.senderAdName}» مقابل '
                '«${request.receiverAdName}» تمت بنجاح',
          ),
        SwapRequestStatus.rejected => (
            'تم رفض طلب المقايضة',
            'طلب مقايضة «${request.senderAdName}» مقابل '
                '«${request.receiverAdName}» اترفض',
          ),
        SwapRequestStatus.cancelled => (
            'تم إلغاء طلب المقايضة',
            'طلب مقايضة «${request.senderAdName}» مقابل '
                '«${request.receiverAdName}» اتلغى',
          ),
        SwapRequestStatus.pending || SwapRequestStatus.completed => ('', ''),
      };
      if (title.isNotEmpty && !request.isChainLeg) {
        await _notifyUser(
          receiverId: otherId,
          senderId: id!,
          type: 'swap_request_${next.name}',
          adId: request.receiverAdId,
          title: title,
          body: body,
        );
      }
      final updated = request.copyWith(status: next, updatedAt: now);
      _replaceSwapRequestLocally(updated);
      swapRequestRespondingId = null;
      emit(RespondSwapRequestSuccessState());
      if (request.isChainLeg) {
        // Sync the sibling leg's fresh state for the chain views.
        await getSwapRequestsData();
      }
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      swapRequestRespondingId = null;
      emit(RespondSwapRequestErrorState(error.toString()));
      return false;
    }
  }

  /// Phase E chain decision side effects, after a leg's status was
  /// written. Accepting one leg alone marks nothing and opens no
  /// chat: only when the sibling leg is also accepted are the three
  /// ads marked swapped and this leg's chat created. Rejecting or
  /// cancelling cancels the still-pending sibling leg, so the
  /// chain ends honestly for everyone. All participants except the
  /// decider are notified.
  Future<void> _afterChainLegDecision(
    SwapRequestModel request,
    SwapRequestStatus next,
    String myId,
  ) async {
    final sibling = await _freshSwapRequest(request.chainSiblingRequestId);
    final decided = request.copyWith(status: next);
    final legs = [decided, if (sibling != null) sibling];
    final group = TripleChainGroup(chainId: request.chainId, legs: legs);
    final chainNames = request.chainAdNames.join('» و«');

    if (next == SwapRequestStatus.accepted &&
        group.state == TripleChainState.fullyAccepted) {
      await _markChainAdsSwapped(group);
      _chainMarkAttempted.add(request.chainId);
      try {
        await ensureChatForRequest(decided);
      } catch (error) {
        AppLogs.error('operation failed', error);
      }
    }
    if ((next == SwapRequestStatus.rejected ||
            next == SwapRequestStatus.cancelled) &&
        sibling != null &&
        sibling.isPending) {
      try {
        final now = DateTime.now().toIso8601String();
        await FirebaseFirestore.instance
            .collection(AppConstants.swapRequestsCollection)
            .doc(sibling.id)
            .update({'status': 'cancelled', 'updatedAt': now});
        _replaceSwapRequestLocally(
          sibling.copyWith(status: SwapRequestStatus.cancelled, updatedAt: now),
        );
      } catch (error) {
        // Reconciliation on any participant's next load retries it.
        AppLogs.error('operation failed', error);
      }
    }

    final (title, body) = switch ((next, group.state)) {
      (SwapRequestStatus.accepted, TripleChainState.fullyAccepted) => (
          'اكتمل قبول المقايضة الثلاثية',
          'الطرفين قبلوا سلسلة «$chainNames» والإعلانات اتميّزت '
              'كمُقايَضة — رتّبوا التسليم في الشات',
        ),
      (SwapRequestStatus.accepted, _) => (
          'طرف قبل المقايضة الثلاثية',
          'واحد من الطرفين قبل سلسلة «$chainNames» — '
              'لسه مستنيين قبول الطرف التاني، ومفيش إعلان اتقايض لسه',
        ),
      (SwapRequestStatus.rejected, _) => (
          'اترفضت المقايضة الثلاثية',
          'طرف رفض سلسلة «$chainNames» فالسلسلة كلها اتلغت، '
              'ومفيش إعلان اتقايض',
        ),
      (SwapRequestStatus.cancelled, _) => (
          'اتلغت المقايضة الثلاثية',
          'سلسلة «$chainNames» اتلغت، ومفيش إعلان اتقايض',
        ),
      _ => ('', ''),
    };
    if (title.isEmpty) return;
    for (final otherId in request.chainParticipantIds.where(
      (uid) => uid != myId,
    )) {
      await _tryNotify(
        receiverId: otherId,
        senderId: myId,
        type: 'swap_request_triple_${next.name}',
        adId: request.receiverAdId,
        swapRequestId: request.id,
        title: title,
        body: body,
      );
    }
  }

  void _markAdsSwappedLocally(SwapRequestModel request) {
    for (final list in [ads, adsNewModel, userAds, favorites]) {
      for (final ad in list) {
        if (ad.adId == request.senderAdId || ad.adId == request.receiverAdId) {
          ad.status = 'swapped';
        }
      }
    }
  }

  // ---- Phase E: triple swaps (chains) + ad deep link ----

  bool tripleSwapStarting = false;
  final Set<String> _chainMarkAttempted = {};
  final Set<String> _chainCancelAttempted = {};
  bool _reconcilingChains = false;

  /// Started chains I participate in, newest first, grouped from
  /// every leg we loaded (party + participant queries, de-duplicated).
  List<TripleChainGroup> get tripleChainGroups {
    final byId = <String, SwapRequestModel>{};
    for (final request in [
      ...chainSwapRequests,
      ...incomingSwapRequests,
      ...outgoingSwapRequests,
    ]) {
      if (request.isChainLeg) byId[request.id] = request;
    }
    return TripleSwap.groupChains(byId.values);
  }

  /// Ads already inside an active (pending/partially accepted)
  /// chain; they cannot start or join another chain meanwhile, so
  /// one item can never be promised to two chains at once.
  Set<String> get activeChainAdIds => {
        for (final group in tripleChainGroups)
          if (group.isActive) ...group.adIds,
      };

  /// Proposed A->B->C->A chains, excluding any trio touching an ad
  /// that is already in an active chain.
  List<TripleChainProposal> get tripleChainProposals {
    final busy = activeChainAdIds;
    return TripleSwap.findChains(
      myAds: userAds,
      allAds: ads,
      viewerId: AppSession.userId,
      blockedIds: blockedIds,
    ).where((chain) => !chain.adIds.any(busy.contains)).toList();
  }

  TripleChainGroup? chainGroupFor(SwapRequestModel request) {
    if (!request.isChainLeg) return null;
    for (final group in tripleChainGroups) {
      if (group.chainId == request.chainId) return group;
    }
    return null;
  }

  bool isChainFullyAccepted(SwapRequestModel request) =>
      chainGroupFor(request)?.state == TripleChainState.fullyAccepted;

  /// Starts a proposed chain: two linked requests (A->B, A->C)
  /// written in one batch, then an in-app notification to each of
  /// the other owners explaining what they give and receive.
  /// Returns 'started', 'already_active' or 'failed'.
  Future<String> startTripleSwap(TripleChainProposal chain) async {
    final id = AppSession.userId;
    final mine = chain.myAd;
    final second = chain.secondAd;
    final third = chain.thirdAd;
    if (id == null ||
        id.isEmpty ||
        mine.iD != id ||
        second.iD == id ||
        third.iD == id ||
        second.iD == third.iD ||
        chain.ads.any((ad) => !ad.isAvailable || ad.adId.isEmpty) ||
        blockedIds.contains(second.iD) ||
        blockedIds.contains(third.iD)) {
      _emitIfOpen(StartTripleSwapErrorState('Invalid triple swap'));
      return 'failed';
    }
    if (chain.adIds.any(activeChainAdIds.contains)) {
      _emitIfOpen(StartTripleSwapErrorState('already_active'));
      return 'already_active';
    }
    tripleSwapStarting = true;
    _emitIfOpen(StartTripleSwapLoadingState());
    try {
      final firestore = FirebaseFirestore.instance;
      final collection = firestore.collection(
        AppConstants.swapRequestsCollection,
      );
      final chainId = collection.doc().id;
      final now = DateTime.now().toIso8601String();
      final participantIds = [id, second.iD, third.iD];
      final adIds = chain.adIds;
      final adNames = chain.ads.map((ad) => ad.name).toList();
      SwapRequestModel leg({
        required String legNumber,
        required AdsModel receiverAd,
        required AdsModel receivesAd,
        required String message,
      }) {
        return SwapRequestModel(
          id: '${chainId}_$legNumber',
          senderId: id,
          receiverId: receiverAd.iD,
          // senderAd = what the receiver receives in the chain,
          // receiverAd = what they give (see triple_swap.dart).
          senderAdId: receivesAd.adId,
          receiverAdId: receiverAd.adId,
          senderAdName: receivesAd.name,
          receiverAdName: receiverAd.name,
          senderAdImage: receivesAd.image,
          receiverAdImage: receiverAd.image,
          message: message,
          createdAt: now,
          updatedAt: now,
          chainId: chainId,
          chainLeg: legNumber,
          chainSiblingRequestId: '${chainId}_${legNumber == '1' ? '2' : '1'}',
          chainInitiatorId: id,
          chainParticipantIds: participantIds,
          chainAdIds: adIds,
          chainAdNames: adNames,
        );
      }

      final legToSecond = leg(
        legNumber: '1',
        receiverAd: second,
        receivesAd: third,
        message: 'مقايضة ثلاثية: هتدي «${second.name}» '
            'وهتاخد «${third.name}». الإعلانات بتتميّز كمُقايَضة '
            'بس لما الطرفين يقبلوا.',
      );
      final legToThird = leg(
        legNumber: '2',
        receiverAd: third,
        receivesAd: mine,
        message: 'مقايضة ثلاثية: هتدي «${third.name}» '
            'وهتاخد «${mine.name}». الإعلانات بتتميّز كمُقايَضة '
            'بس لما الطرفين يقبلوا.',
      );
      final batch = firestore.batch();
      batch.set(collection.doc(legToSecond.id), legToSecond.toFireStore());
      batch.set(collection.doc(legToThird.id), legToThird.toFireStore());
      await batch.commit();
      chainSwapRequests = [legToSecond, legToThird, ...chainSwapRequests];
      outgoingSwapRequests = [legToSecond, legToThird, ...outgoingSwapRequests];
      // Notifications are best-effort after the batch: the requests
      // themselves are the source of truth in «طلبات المقايضة».
      await _tryNotify(
        receiverId: second.iD,
        senderId: id,
        type: 'swap_request_triple',
        adId: second.adId,
        swapRequestId: legToSecond.id,
        title: 'طلب مقايضة ثلاثية',
        body: 'هتدي «${second.name}» وهتاخد «${third.name}» '
            'ضمن مقايضة ثلاثية — اقبل أو ارفض من طلبات المقايضة',
      );
      await _tryNotify(
        receiverId: third.iD,
        senderId: id,
        type: 'swap_request_triple',
        adId: third.adId,
        swapRequestId: legToThird.id,
        title: 'طلب مقايضة ثلاثية',
        body: 'هتدي «${third.name}» وهتاخد «${mine.name}» '
            'ضمن مقايضة ثلاثية — اقبل أو ارفض من طلبات المقايضة',
      );
      tripleSwapStarting = false;
      _emitIfOpen(StartTripleSwapSuccessState());
      return 'started';
    } catch (error) {
      AppLogs.error('operation failed', error);
      tripleSwapStarting = false;
      _emitIfOpen(StartTripleSwapErrorState(error.toString()));
      return 'failed';
    }
  }

  /// Cancels a whole chain I started (or participate in): every
  /// still-pending leg is cancelled; an already-accepted leg stays
  /// accepted in the data but the chain reads cancelled everywhere,
  /// and no ad is marked swapped for it.
  Future<bool> cancelTripleChain(TripleChainGroup group) async {
    final id = AppSession.userId;
    if (id == null || !group.participantIds.contains(id)) return false;
    var cancelledAny = false;
    for (final leg in group.legs.where((leg) => leg.isPending)) {
      // The initiator is the sender of both legs; any participant
      // may cancel a pending leg once the chain is broken (rules).
      if (leg.senderId != id && group.state != TripleChainState.cancelled) {
        continue;
      }
      try {
        final now = DateTime.now().toIso8601String();
        await FirebaseFirestore.instance
            .collection(AppConstants.swapRequestsCollection)
            .doc(leg.id)
            .update({'status': 'cancelled', 'updatedAt': now});
        _replaceSwapRequestLocally(
          leg.copyWith(status: SwapRequestStatus.cancelled, updatedAt: now),
        );
        cancelledAny = true;
      } catch (error) {
        AppLogs.error('operation failed', error);
      }
    }
    if (cancelledAny) {
      for (final otherId in group.participantIds.where((uid) => uid != id)) {
        await _tryNotify(
          receiverId: otherId,
          senderId: id,
          type: 'swap_request_triple_cancelled',
          adId: group.adIds.isEmpty ? '' : group.adIds.first,
          title: 'اتلغت المقايضة الثلاثية',
          body: 'السلسلة اللي فيها «${group.adNames.join('» و«')}» '
              'اتلغت، ومفيش إعلان اتقايض',
        );
      }
      _emitIfOpen(TripleChainChangedState());
      await getSwapRequestsData();
    }
    return cancelledAny;
  }

  Future<SwapRequestModel?> _freshSwapRequest(String requestId) async {
    if (requestId.isEmpty) return null;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(AppConstants.swapRequestsCollection)
          .doc(requestId)
          .get();
      final data = snapshot.data();
      if (data == null) return null;
      return SwapRequestModel.fromFireStore(snapshot.id, data);
    } catch (error) {
      // Pre-phase-E published rules refuse reading the sibling leg;
      // the decision itself is already written either way.
      AppLogs.error('operation failed', error);
      return null;
    }
  }

  Future<void> _tryNotify({
    required String receiverId,
    required String senderId,
    required String type,
    required String adId,
    required String title,
    required String body,
    String swapRequestId = '',
  }) async {
    try {
      await _notifyUser(
        receiverId: receiverId,
        senderId: senderId,
        type: type,
        adId: adId,
        title: title,
        body: body,
        swapRequestId: swapRequestId,
      );
    } catch (error) {
      // e.g. the receiver blocked me meanwhile: the request/chain
      // state itself is already written and stays honest.
      AppLogs.error('operation failed', error);
    }
  }

  /// Marks the three chain ads `swapped`, each through a leg that
  /// names it and that I am a party to (the rules require both
  /// legs accepted). The initiator is a party to both legs and can
  /// mark all three; B covers B+C, C covers A+C, and reconciliation
  /// on the initiator's next load covers any remainder.
  Future<void> _markChainAdsSwapped(TripleChainGroup group) async {
    final id = AppSession.userId;
    if (id == null || group.state != TripleChainState.fullyAccepted) return;
    final firestore = FirebaseFirestore.instance;
    for (final adId in group.adIds) {
      SwapRequestModel? viaLeg;
      for (final leg in group.legs) {
        if (leg.isParty(id) &&
            (leg.senderAdId == adId || leg.receiverAdId == adId)) {
          viaLeg = leg;
          break;
        }
      }
      if (viaLeg == null) continue;
      try {
        await firestore.collection(AppConstants.adsCollection).doc(adId).update(
          {'status': 'swapped', 'swapRequestId': viaLeg.id},
        );
        for (final list in [ads, adsNewModel, userAds, favorites]) {
          for (final ad in list) {
            if (ad.adId == adId) ad.status = 'swapped';
          }
        }
      } catch (error) {
        AppLogs.error('operation failed', error);
      }
    }
  }

  /// Self-healing after loading requests: a pending leg whose
  /// sibling was rejected/cancelled gets cancelled (any participant
  /// may, per the rules), and a fully-accepted chain's ads get
  /// marked swapped. Each is attempted once per session per chain
  /// so ordinary reloads do not rewrite Firestore.
  Future<void> _reconcileTripleChains() async {
    if (_reconcilingChains) return;
    _reconcilingChains = true;
    try {
      for (final group in tripleChainGroups) {
        if (group.state == TripleChainState.cancelled) {
          for (final leg in group.legs.where((leg) => leg.isPending)) {
            if (!_chainCancelAttempted.add(leg.id)) continue;
            try {
              final now = DateTime.now().toIso8601String();
              await FirebaseFirestore.instance
                  .collection(AppConstants.swapRequestsCollection)
                  .doc(leg.id)
                  .update({'status': 'cancelled', 'updatedAt': now});
              _replaceSwapRequestLocally(
                leg.copyWith(
                  status: SwapRequestStatus.cancelled,
                  updatedAt: now,
                ),
              );
            } catch (error) {
              AppLogs.error('operation failed', error);
            }
          }
        }
        if (group.state == TripleChainState.fullyAccepted &&
            _chainMarkAttempted.add(group.chainId)) {
          await _markChainAdsSwapped(group);
        }
      }
    } finally {
      _reconcilingChains = false;
    }
  }

  /// Phase E deep link: loads one ad by id for `baddilha://ad/<id>`
  /// and the landing share link. Returns null when the ad does not
  /// exist, is hidden (and not mine / not the admin's view), or its
  /// owner is blocked by me — the caller shows the honest
  /// not-available state for all of those.
  Future<AdsModel?> fetchAdById(String adId) async {
    if (adId.isEmpty) return null;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(AppConstants.adsCollection)
          .doc(adId)
          .get();
      final data = snapshot.data();
      if (data == null) return null;
      final ad = AdsModel.fromFireStore({...data, 'adId': snapshot.id});
      if (ad.isHidden && ad.iD != AppSession.userId && !isAdmin) {
        return null;
      }
      if (ad.iD != AppSession.userId && blockedIds.contains(ad.iD)) {
        return null;
      }
      return ad;
    } catch (error) {
      AppLogs.error('operation failed', error);
      rethrow;
    }
  }

  Future<void> _notifyUser({
    required String receiverId,
    required String senderId,
    required String type,
    required String adId,
    required String title,
    required String body,
    String swapRequestId = '',
    String chatId = '',
  }) async {
    final notification = NotificationModel(
      id: '',
      title: title,
      body: body,
      type: type,
      adId: adId,
      senderId: senderId,
      swapRequestId: swapRequestId,
      chatId: chatId,
      createdAt: DateTime.now().toIso8601String(),
    );
    await FirebaseFirestore.instance
        .collection(AppConstants.usersCollection)
        .doc(receiverId)
        .collection(AppConstants.notificationsSubcollection)
        .add(notification.toFireStore());
  }

  bool adSaving = false;

  /// Edits one of my ads (texts, category/product, swap target and
  /// photos). New photos upload to Cloudinary first; if any upload
  /// fails nothing is saved, so the ad never loses photos silently.
  Future<bool> updateAd({
    required AdsModel ad,
    required String name,
    required String desc,
    required String categoryName,
    required String productName,
    required String swapCategoryName,
    required String swapProductName,
    required List<AdImageItem> imageItems,
    required String cityId,
    String area = '',
    double? latitude,
    double? longitude,
    required String condition,
    required String cashDifferenceMode,
    double? cashDifferenceAmount,
  }) async {
    final id = AppSession.userId;
    if (id == null ||
        id.isEmpty ||
        ad.adId.isEmpty ||
        ad.iD != id ||
        imageItems.isEmpty ||
        imageItems.length > CloudinaryImageService.maxImagesPerAd ||
        !AdOptions.isValidCityId(cityId) ||
        !AdOptions.isValidCondition(condition) ||
        !AdOptions.isValidCashDifferenceMode(cashDifferenceMode) ||
        ((latitude == null) != (longitude == null)) ||
        (latitude != null &&
            !AdOptions.hasValidCoordinates(latitude, longitude))) {
      emit(UpdateAdErrorState('Not your ad'));
      return false;
    }
    adSaving = true;
    emit(UpdateAdLoadingState());
    try {
      final urls = await _resolveImageUrls(imageItems);
      await FirebaseFirestore.instance
          .collection(AppConstants.adsCollection)
          .doc(ad.adId)
          .update({
        'name': name.trim(),
        'desc': desc.trim(),
        'categoryName': categoryName,
        'productName': productName,
        'swapCategoryName': swapCategoryName,
        'swapProductName': swapProductName,
        'image': urls.first,
        'images': urls,
        'cityId': cityId,
        'area': area.trim(),
        'latitude': latitude ?? FieldValue.delete(),
        'longitude': longitude ?? FieldValue.delete(),
        'condition': condition,
        'cashDifferenceMode': cashDifferenceMode,
        'cashDifferenceAmount': cashDifferenceMode == AdOptions.cashAllowed &&
                cashDifferenceAmount != null &&
                cashDifferenceAmount > 0
            ? cashDifferenceAmount
            : FieldValue.delete(),
        // viewsCount/favoritesCount are deliberately untouched:
        // the owner can never rewrite their own stats (rules too).
      });
      ad
        ..image = urls.first
        ..images = urls
        ..name = name.trim()
        ..desc = desc.trim()
        ..categoryName = categoryName
        ..productName = productName
        ..swapCategoryName = swapCategoryName
        ..swapProductName = swapProductName
        ..cityId = cityId
        ..area = area.trim()
        ..latitude = latitude
        ..longitude = longitude
        ..condition = condition
        ..cashDifferenceMode = cashDifferenceMode
        ..cashDifferenceAmount = cashDifferenceMode == AdOptions.cashAllowed
            ? cashDifferenceAmount
            : null;
      adSaving = false;
      emit(UpdateAdSuccessState());
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      adSaving = false;
      emit(UpdateAdErrorState(error.toString()));
      return false;
    }
  }

  /// Deletes one of my ads. The UI confirms first.
  Future<bool> deleteAd(AdsModel ad) async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty || ad.adId.isEmpty || ad.iD != id) {
      emit(DeleteAdErrorState('Not your ad'));
      return false;
    }
    emit(DeleteAdLoadingState());
    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.adsCollection)
          .doc(ad.adId)
          .delete();
      userAds.removeWhere((item) => item.adId == ad.adId);
      ads.removeWhere((item) => item.adId == ad.adId);
      adsNewModel.removeWhere((item) => item.adId == ad.adId);
      emit(DeleteAdSuccessState());
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      emit(DeleteAdErrorState(error.toString()));
      return false;
    }
  }

  /// Renews one of my ads for another 30 days from now. A plain
  /// owner update of `expiresAt` only — allowed by the current
  /// Firestore rules (owner, status/counters untouched), so this
  /// works before the tightened rules file is published.
  Future<bool> renewAd(AdsModel ad) async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty || ad.adId.isEmpty || ad.iD != id) {
      emit(RenewAdErrorState('Not your ad'));
      return false;
    }
    emit(RenewAdLoadingState());
    try {
      final renewed = AdExpiry.renewedExpiresAt(DateTime.now());
      await FirebaseFirestore.instance
          .collection(AppConstants.adsCollection)
          .doc(ad.adId)
          .update({'expiresAt': renewed});
      for (final list in [ads, adsNewModel, userAds, favorites]) {
        for (final item in list) {
          if (item.adId == ad.adId) item.expiresAt = renewed;
        }
      }
      ad.expiresAt = renewed;
      emit(RenewAdSuccessState());
      return true;
    } catch (error) {
      AppLogs.error('ad renewal failed', error);
      emit(RenewAdErrorState(error.toString()));
      return false;
    }
  }

  /// The saved add-ad draft, if any (local only).
  AdDraft? get adDraft =>
      AdDraft.tryDecode(CachingHelper.getString(AppConstants.adDraftCacheKey));

  /// Autosaves the add-ad draft locally. An empty draft clears
  /// the stored one instead of saving blanks.
  Future<void> saveAdDraft(AdDraft draft) async {
    if (draft.isEmpty) {
      await CachingHelper.remove(AppConstants.adDraftCacheKey);
    } else {
      await CachingHelper.saveString(
        AppConstants.adDraftCacheKey,
        draft.encode(),
      );
    }
  }

  Future<void> clearAdDraft() async {
    await CachingHelper.remove(AppConstants.adDraftCacheKey);
    emit(AdDraftChangedState());
  }

  // ---- Phase B: ad stats (views / favorites / requests) ----

  /// Incoming swap requests targeting [adId], from the loaded
  /// requests. Exact for the owner, who loads all their incoming
  /// requests; never shown for someone else's ad.
  int incomingRequestsCountForAd(String adId) => incomingSwapRequests
      .where((request) => request.receiverAdId == adId)
      .length;

  void _adjustAdCounterLocally(
    String adId, {
    int viewsDelta = 0,
    int favoritesDelta = 0,
    AdsModel? except,
  }) {
    for (final list in [ads, adsNewModel, userAds, favorites]) {
      for (final item in list) {
        if (item.adId == adId && !identical(item, except)) {
          item.viewsCount += viewsDelta;
          if (item.viewsCount < 0) item.viewsCount = 0;
          item.favoritesCount += favoritesDelta;
          if (item.favoritesCount < 0) item.favoritesCount = 0;
        }
      }
    }
    emit(AdStatsChangedState());
  }

  /// Counts one detail-page open of someone else's ad. Called once
  /// per open by the details view; my own ad never counts, and a
  /// failed write (e.g. rules not published yet) leaves the shown
  /// count unchanged instead of pretending.
  Future<void> recordAdView(AdsModel ad) async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty || ad.adId.isEmpty || ad.iD == id) {
      return;
    }
    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.adsCollection)
          .doc(ad.adId)
          .update({'viewsCount': FieldValue.increment(1)});
      // The details view holds this same object; adjust it directly
      // too in case it is not in any loaded list.
      ad.viewsCount += 1;
      _adjustAdCounterLocally(ad.adId, viewsDelta: 1, except: ad);
    } catch (error) {
      AppLogs.error('views counter update failed', error);
    }
  }

  // ---- Phase A: chat, completion confirmation, ratings ----

  /// Conversations for accepted/completed swaps, last activity
  /// first, kept live by a Firestore subscription.
  List<ChatModel> chats = [];
  bool chatsLoading = false;
  String? chatsError;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _chatsSubscription;

  int get unreadChatsCount =>
      chats.fold(0, (sum, chat) => sum + chat.unreadFor(AppSession.userId));

  /// Messages of the currently open chat, oldest first.
  List<ChatMessageModel> chatMessages = [];
  bool chatMessagesLoading = false;
  String? chatMessagesError;
  String? openChatRequestId;
  bool chatSending = false;
  bool chatImageSending = false;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _messagesSubscription;

  /// Swap request ids I already rated (one rating per party).
  Set<String> ratedRequestIds = {};
  String? confirmingRequestId;
  bool ratingSubmitting = false;

  /// Public rating/completion stats by uid (profile + ad owners).
  final Map<String, UserRatingStats> userStatsById = {};
  final Set<String> userStatsLoadingIds = {};
  final Set<String> userStatsErrorIds = {};

  UserRatingStats? get myStats => userStatsById[AppSession.userId];

  void _emitIfOpen(SwapStates state) {
    if (!isClosed) emit(state);
  }

  /// Subscribes to my conversations. Safe to call repeatedly; the
  /// previous subscription is replaced.
  void getChatsData() {
    final id = AppSession.userId;
    if (id == null || id.isEmpty) {
      chats = [];
      _emitIfOpen(GetChatsSuccessState());
      return;
    }
    chatsLoading = true;
    chatsError = null;
    _emitIfOpen(GetChatsLoadingState());
    _chatsSubscription?.cancel();
    _chatsSubscription = FirebaseFirestore.instance
        .collection(AppConstants.chatsCollection)
        .where('participantIds', arrayContains: id)
        .snapshots()
        .listen(
      (value) {
        chats = value.docs
            .map(
              (element) => ChatModel.fromFireStore(element.id, element.data()),
            )
            .toList()
          ..sort((a, b) => b.sortKey.compareTo(a.sortKey));
        chatsLoading = false;
        chatsError = null;
        _emitIfOpen(GetChatsSuccessState());
        // A message arriving in the chat on screen is read at once.
        final openId = openChatRequestId;
        if (openId != null) {
          for (final chat in chats) {
            if (chat.id == openId && chat.unreadFor(id) > 0) {
              markChatRead(chat.id);
            }
          }
        }
      },
      onError: (Object error) {
        AppLogs.error('operation failed', error);
        chatsLoading = false;
        chatsError = error.toString();
        _emitIfOpen(GetChatsErrorState(error.toString()));
      },
    );
  }

  /// The chat document for [request], creating it on first use.
  /// Chat id == swap request id, so both parties converge on the
  /// same document; if the other party created it first, theirs is
  /// used. Only accepted/completed requests between the two parties
  /// may have a chat (the rules enforce the same).
  Future<ChatModel?> ensureChatForRequest(SwapRequestModel request) async {
    final id = AppSession.userId;
    if (!request.canChatBy(id)) return null;
    final ref = FirebaseFirestore.instance
        .collection(AppConstants.chatsCollection)
        .doc(request.id);
    final existing = await ref.get();
    final existingData = existing.data();
    if (existingData != null) {
      return ChatModel.fromFireStore(existing.id, existingData);
    }
    final now = DateTime.now().toIso8601String();
    final chat = ChatModel(
      id: request.id,
      swapRequestId: request.id,
      senderId: request.senderId,
      receiverId: request.receiverId,
      participantIds: [request.senderId, request.receiverId],
      senderAdName: request.senderAdName,
      receiverAdName: request.receiverAdName,
      senderAdImage: request.senderAdImage,
      receiverAdImage: request.receiverAdImage,
      unreadCounts: {request.senderId: 0, request.receiverId: 0},
      createdAt: now,
      updatedAt: now,
    );
    try {
      await ref.set(chat.toFireStore());
      return chat;
    } catch (error) {
      // The other party may have created it in the same moment;
      // a second create is denied by the rules, so re-read.
      final retry = await ref.get();
      final retryData = retry.data();
      if (retryData != null) {
        return ChatModel.fromFireStore(retry.id, retryData);
      }
      rethrow;
    }
  }

  /// Opens the chat for [request]: ensures the chat document,
  /// subscribes to its messages and marks it read.
  Future<bool> openChat(SwapRequestModel request) async {
    chatMessages = [];
    chatMessagesLoading = true;
    chatMessagesError = null;
    openChatRequestId = request.id;
    _emitIfOpen(GetChatMessagesLoadingState());
    try {
      final chat = await ensureChatForRequest(request);
      if (chat == null) {
        chatMessagesLoading = false;
        chatMessagesError = 'Chat is not available for this request';
        _emitIfOpen(GetChatMessagesErrorState(chatMessagesError!));
        return false;
      }
      await _messagesSubscription?.cancel();
      _messagesSubscription = FirebaseFirestore.instance
          .collection(AppConstants.chatsCollection)
          .doc(chat.id)
          .collection(AppConstants.chatMessagesSubcollection)
          .snapshots()
          .listen(
        (value) {
          chatMessages = value.docs
              .map(
                (element) => ChatMessageModel.fromFireStore(
                  element.id,
                  element.data(),
                ),
              )
              .toList()
            ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
          chatMessagesLoading = false;
          chatMessagesError = null;
          _emitIfOpen(GetChatMessagesSuccessState());
        },
        onError: (Object error) {
          AppLogs.error('operation failed', error);
          chatMessagesLoading = false;
          chatMessagesError = error.toString();
          _emitIfOpen(GetChatMessagesErrorState(error.toString()));
        },
      );
      await markChatRead(chat.id);
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      chatMessagesLoading = false;
      chatMessagesError = error.toString();
      _emitIfOpen(GetChatMessagesErrorState(error.toString()));
      return false;
    }
  }

  /// Leaves the open chat (screen disposed): stops the messages
  /// subscription so unread counters work again for new messages.
  void closeChat() {
    _messagesSubscription?.cancel();
    _messagesSubscription = null;
    openChatRequestId = null;
    chatMessages = [];
  }

  /// Zeroes my unread counter on [chatId] in a transaction, so the
  /// other party's counter is never touched from stale local data.
  Future<void> markChatRead(String chatId) async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty) return;
    try {
      final ref = FirebaseFirestore.instance
          .collection(AppConstants.chatsCollection)
          .doc(chatId);
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(ref);
        final data = snapshot.data();
        if (data == null) return;
        final chat = ChatModel.fromFireStore(snapshot.id, data);
        if (!chat.isParty(id) || chat.unreadFor(id) == 0) return;
        transaction.update(ref, {
          'unreadCounts': {...chat.unreadCounts, id: 0},
          'updatedAt': DateTime.now().toIso8601String(),
        });
      });
    } catch (error) {
      AppLogs.error('operation failed', error);
    }
  }

  Future<bool> sendChatText(SwapRequestModel request, String text) {
    return _sendChatMessage(
      request,
      type: ChatMessageType.text,
      text: text.trim(),
    );
  }

  Future<bool> sendChatLocation(
    SwapRequestModel request, {
    required String locationText,
    double? latitude,
    double? longitude,
  }) {
    return _sendChatMessage(
      request,
      type: ChatMessageType.location,
      locationText: locationText.trim(),
      latitude: latitude,
      longitude: longitude,
    );
  }

  /// Picks one photo, uploads it through the existing Cloudinary
  /// service and sends it as an image message. A cancelled pick is
  /// a silent no-op; an upload failure sends nothing.
  Future<bool> sendChatImage(SwapRequestModel request) async {
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked == null) return false;
    chatImageSending = true;
    _emitIfOpen(SendChatMessageLoadingState());
    try {
      final url = await _imageService.upload(picked);
      chatImageSending = false;
      return await _sendChatMessage(
        request,
        type: ChatMessageType.image,
        imageUrl: url,
      );
    } catch (error) {
      AppLogs.error('operation failed', error);
      chatImageSending = false;
      _emitIfOpen(SendChatMessageErrorState(error.toString()));
      return false;
    }
  }

  /// Writes the message and moves the chat summary (last message +
  /// the other party's unread counter) in one transaction, then
  /// notifies the other party in their in-app inbox.
  Future<bool> _sendChatMessage(
    SwapRequestModel request, {
    required ChatMessageType type,
    String text = '',
    String imageUrl = '',
    String locationText = '',
    double? latitude,
    double? longitude,
  }) async {
    final id = AppSession.userId;
    if (id == null ||
        !request.canChatBy(id) ||
        !ChatMessageModel.isValidDraft(
          type: type,
          text: text,
          imageUrl: imageUrl,
          locationText: locationText,
          latitude: latitude,
          longitude: longitude,
        )) {
      _emitIfOpen(SendChatMessageErrorState('Invalid chat message'));
      return false;
    }
    chatSending = true;
    _emitIfOpen(SendChatMessageLoadingState());
    try {
      final chat = await ensureChatForRequest(request);
      if (chat == null) {
        throw StateError('Chat is not available for this request');
      }
      final now = DateTime.now().toIso8601String();
      final firestore = FirebaseFirestore.instance;
      final chatRef =
          firestore.collection(AppConstants.chatsCollection).doc(chat.id);
      final messageRef =
          chatRef.collection(AppConstants.chatMessagesSubcollection).doc();
      final message = ChatMessageModel(
        id: messageRef.id,
        senderId: id,
        type: type,
        text: text,
        imageUrl: imageUrl,
        locationText: locationText,
        latitude: latitude,
        longitude: longitude,
        createdAt: now,
      );
      await firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(chatRef);
        final data = snapshot.data();
        if (data == null) {
          throw StateError('Chat document is missing');
        }
        final current = ChatModel.fromFireStore(snapshot.id, data);
        final otherId = current.otherPartyId(id);
        transaction.set(messageRef, message.toFireStore());
        transaction.update(chatRef, {
          'lastMessageText': type == ChatMessageType.text ? text : '',
          'lastMessageType': type.name,
          'lastMessageSenderId': id,
          'lastMessageAt': now,
          'unreadCounts': {
            ...current.unreadCounts,
            id: current.unreadFor(id),
            otherId: current.unreadFor(otherId) + 1,
          },
          'updatedAt': now,
        });
      });
      chatSending = false;
      _emitIfOpen(SendChatMessageSuccessState());
      // The message is delivered; a failed inbox notification is
      // logged, never reported as a failed message.
      try {
        await _notifyUser(
          receiverId: request.otherPartyId(id),
          senderId: id,
          type: 'chat_message',
          adId: request.receiverAdId,
          swapRequestId: request.id,
          chatId: chat.id,
          title: 'رسالة جديدة',
          body: switch (type) {
            ChatMessageType.text => text,
            ChatMessageType.image => 'بعتلك صورة في محادثة المقايضة',
            ChatMessageType.location => 'شارك مكان لقاء: $locationText',
          },
        );
      } catch (error) {
        AppLogs.error('operation failed', error);
      }
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      chatSending = false;
      _emitIfOpen(SendChatMessageErrorState(error.toString()));
      return false;
    }
  }

  /// Confirms "the swap happened" for my side. The second party's
  /// confirmation completes the request, writes the public
  /// completed-swap record and opens ratings. Idempotent: confirming
  /// an already-completed swap only backfills a missing record.
  Future<bool> confirmSwapCompletion(SwapRequestModel request) async {
    final id = AppSession.userId;
    if (id == null ||
        id.isEmpty ||
        !request.isParty(id) ||
        request.isChainLeg) {
      // Chain legs have no pairwise confirmation (see triple_swap).
      _emitIfOpen(ConfirmSwapErrorState('Not a party to this swap'));
      return false;
    }
    confirmingRequestId = request.id;
    _emitIfOpen(ConfirmSwapLoadingState());
    try {
      final ref = FirebaseFirestore.instance
          .collection(AppConstants.swapRequestsCollection)
          .doc(request.id);
      final snapshot = await ref.get();
      final data = snapshot.data();
      if (data == null) {
        throw StateError('Swap request not found');
      }
      var current = SwapRequestModel.fromFireStore(snapshot.id, data);
      if (!current.isCompleted) {
        final now = DateTime.now().toIso8601String();
        final update = current.confirmationUpdate(id, now);
        if (update.isEmpty) {
          // Already confirmed by me, or no longer accepted.
          confirmingRequestId = null;
          _replaceSwapRequestLocally(current);
          _emitIfOpen(ConfirmSwapSuccessState());
          return current.confirmedBy(id);
        }
        await ref.update(update);
        current = current.copyWith(
          status: update.containsKey('status')
              ? SwapRequestStatus.completed
              : current.status,
          senderConfirmedAt: update['senderConfirmedAt'] as String? ??
              current.senderConfirmedAt,
          receiverConfirmedAt: update['receiverConfirmedAt'] as String? ??
              current.receiverConfirmedAt,
          completedAt: update['completedAt'] as String? ?? current.completedAt,
          updatedAt: now,
        );
      }
      _replaceSwapRequestLocally(current);
      if (current.isCompleted) {
        await _ensureCompletedSwapRecord(current);
        userStatsById.remove(id);
        loadUserStats(id);
      }
      confirmingRequestId = null;
      _emitIfOpen(ConfirmSwapSuccessState());
      try {
        await _notifyUser(
          receiverId: current.otherPartyId(id),
          senderId: id,
          type: current.isCompleted ? 'swap_completed' : 'swap_confirmed',
          adId: current.receiverAdId,
          swapRequestId: current.id,
          chatId: current.id,
          title: current.isCompleted
              ? 'اكتملت المقايضة'
              : 'الطرف التاني أكد المقايضة',
          body: current.isCompleted
              ? 'مقايضة «${current.senderAdName}» مقابل '
                  '«${current.receiverAdName}» اكتملت — قيّم الطرف التاني'
              : 'أكد إن مقايضة «${current.senderAdName}» مقابل '
                  '«${current.receiverAdName}» تمت — أكد أنت كمان',
        );
      } catch (error) {
        AppLogs.error('operation failed', error);
      }
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      confirmingRequestId = null;
      _emitIfOpen(ConfirmSwapErrorState(error.toString()));
      return false;
    }
  }

  void _replaceSwapRequestLocally(SwapRequestModel updated) {
    incomingSwapRequests = incomingSwapRequests
        .map((item) => item.id == updated.id ? updated : item)
        .toList();
    outgoingSwapRequests = outgoingSwapRequests
        .map((item) => item.id == updated.id ? updated : item)
        .toList();
    chainSwapRequests = chainSwapRequests
        .map((item) => item.id == updated.id ? updated : item)
        .toList();
  }

  /// Writes `completedSwaps/{requestId}` once. Best-effort backfill:
  /// an existing record (written by the other party) is success.
  Future<void> _ensureCompletedSwapRecord(SwapRequestModel request) async {
    if (!request.isCompleted) return;
    try {
      final ref = FirebaseFirestore.instance
          .collection(AppConstants.completedSwapsCollection)
          .doc(request.id);
      final existing = await ref.get();
      if (existing.data() != null) return;
      final record = CompletedSwapModel(
        id: request.id,
        swapRequestId: request.id,
        senderId: request.senderId,
        receiverId: request.receiverId,
        participantIds: [request.senderId, request.receiverId],
        senderAdName: request.senderAdName,
        receiverAdName: request.receiverAdName,
        senderAdImage: request.senderAdImage,
        receiverAdImage: request.receiverAdImage,
        completedAt: request.completedAt.isNotEmpty
            ? request.completedAt
            : DateTime.now().toIso8601String(),
      );
      await ref.set(record.toFireStore());
    } catch (error) {
      AppLogs.error('operation failed', error);
    }
  }

  /// Loads which swaps I already rated, so rating buttons hide.
  Future<void> getMyRatingsData() async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty) return;
    try {
      final value = await FirebaseFirestore.instance
          .collection(AppConstants.ratingsCollection)
          .where('raterId', isEqualTo: id)
          .get();
      ratedRequestIds = value.docs
          .map(
            (element) => RatingModel.fromFireStore(
              element.id,
              element.data(),
            ).swapRequestId,
          )
          .where((requestId) => requestId.isNotEmpty)
          .toSet();
      _emitIfOpen(GetSwapRequestsSuccessState());
    } catch (error) {
      AppLogs.error('operation failed', error);
    }
  }

  /// Rates the other party of a completed swap, once. The
  /// deterministic document id and the create-only rules reject a
  /// second rating even if the local check is bypassed.
  Future<bool> submitRating(
    SwapRequestModel request, {
    required int stars,
    String comment = '',
  }) async {
    final id = AppSession.userId;
    if (id == null ||
        !request.canRateBy(
          id,
          alreadyRated: ratedRequestIds.contains(request.id),
        ) ||
        !RatingModel.isValidDraft(stars: stars, comment: comment)) {
      _emitIfOpen(SubmitRatingErrorState('Invalid rating'));
      return false;
    }
    ratingSubmitting = true;
    _emitIfOpen(SubmitRatingLoadingState());
    try {
      final docId = RatingModel.documentId(request.id, id);
      final ref = FirebaseFirestore.instance
          .collection(AppConstants.ratingsCollection)
          .doc(docId);
      final existing = await ref.get();
      if (existing.data() != null) {
        ratedRequestIds = {...ratedRequestIds, request.id};
        ratingSubmitting = false;
        _emitIfOpen(SubmitRatingErrorState('Already rated'));
        return false;
      }
      final rating = RatingModel(
        id: docId,
        swapRequestId: request.id,
        raterId: id,
        rateeId: request.otherPartyId(id),
        stars: stars,
        comment: comment.trim(),
        raterName: userModel?.fullName ?? '',
        createdAt: DateTime.now().toIso8601String(),
      );
      await ref.set(rating.toFireStore());
      ratedRequestIds = {...ratedRequestIds, request.id};
      userStatsById.remove(rating.rateeId);
      ratingSubmitting = false;
      _emitIfOpen(SubmitRatingSuccessState());
      try {
        await _notifyUser(
          receiverId: rating.rateeId,
          senderId: id,
          type: 'swap_rated',
          adId: request.receiverAdId,
          swapRequestId: request.id,
          chatId: request.id,
          title: 'وصلك تقييم جديد',
          body: 'قيّمك بـ $stars من 5 في مقايضة '
              '«${request.senderAdName}» مقابل «${request.receiverAdName}»',
        );
      } catch (error) {
        AppLogs.error('operation failed', error);
      }
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      ratingSubmitting = false;
      _emitIfOpen(SubmitRatingErrorState(error.toString()));
      return false;
    }
  }

  /// Public stats (average stars, ratings, successful swaps and
  /// history) for [uid], cached per user. Used by my profile and by
  /// the ad-owner line on ad details.
  Future<void> loadUserStats(String? uid, {bool force = false}) async {
    if (uid == null || uid.isEmpty) return;
    if (!force &&
        (userStatsById.containsKey(uid) || userStatsLoadingIds.contains(uid))) {
      return;
    }
    userStatsLoadingIds.add(uid);
    userStatsErrorIds.remove(uid);
    _emitIfOpen(GetUserStatsLoadingState());
    try {
      final firestore = FirebaseFirestore.instance;
      final ratingsValue = await firestore
          .collection(AppConstants.ratingsCollection)
          .where('rateeId', isEqualTo: uid)
          .get();
      final swapsValue = await firestore
          .collection(AppConstants.completedSwapsCollection)
          .where('participantIds', arrayContains: uid)
          .get();
      userStatsById[uid] = UserRatingStats.fromRecords(
        uid: uid,
        ratings: ratingsValue.docs
            .map(
              (element) =>
                  RatingModel.fromFireStore(element.id, element.data()),
            )
            .toList(),
        completedSwaps: swapsValue.docs
            .map(
              (element) =>
                  CompletedSwapModel.fromFireStore(element.id, element.data()),
            )
            .toList(),
      );
      userStatsLoadingIds.remove(uid);
      _emitIfOpen(GetUserStatsSuccessState());
    } catch (error) {
      AppLogs.error('operation failed', error);
      userStatsLoadingIds.remove(uid);
      userStatsErrorIds.add(uid);
      _emitIfOpen(GetUserStatsErrorState(error.toString()));
    }
  }

  // ---- Phase C: reports, blocking, admin panel ----

  /// True only for the admin account. Client-side gate for showing
  /// the panel; `firestore.rules` independently require the same
  /// email in the auth token for reports/admin writes.
  bool get isAdmin =>
      AdminAccess.isAdminEmail(userModel?.email) ||
      AdminAccess.isAdminEmail(FirebaseAuth.instance.currentUser?.email);

  /// Users I blocked (`users/{myUid}/blocked`), newest first.
  List<BlockedUserModel> blockedUsers = [];
  bool blockedLoading = false;
  String? blockedError;

  Set<String> get blockedIds => blockedUsers.map((user) => user.uid).toSet();

  bool isBlocked(String? uid) =>
      uid != null && uid.isNotEmpty && blockedIds.contains(uid);

  Future<void> getBlockedData() async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty) {
      blockedUsers = [];
      emit(GetBlockedSuccessState());
      return;
    }
    blockedLoading = true;
    blockedError = null;
    emit(GetBlockedLoadingState());
    try {
      final value = await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(id)
          .collection(AppConstants.blockedSubcollection)
          .get();
      blockedUsers = value.docs
          .map(
            (element) =>
                BlockedUserModel.fromFireStore(element.id, element.data()),
          )
          .toList()
        ..sort((a, b) => b.blockedAt.compareTo(a.blockedAt));
      blockedLoading = false;
      _blockedLoaded = true;
      emit(GetBlockedSuccessState());
    } catch (error) {
      AppLogs.error('operation failed', error);
      blockedLoading = false;
      blockedError = error.toString();
      emit(GetBlockedErrorState(error.toString()));
    }
  }

  /// Blocks [uid]: their ads/requests disappear from my lists at
  /// once (visibility getters), and the rules refuse new swap
  /// requests between us in either direction. Optimistic locally,
  /// rolled back if Firestore rejects the write.
  Future<bool> blockUser({
    required String uid,
    String name = '',
    String image = '',
  }) async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty || uid.isEmpty || uid == id) {
      emit(BlockUserErrorState('Invalid block'));
      return false;
    }
    if (isBlocked(uid)) return true;
    final blocked = BlockedUserModel(
      uid: uid,
      name: name.trim(),
      image: image,
      blockedAt: DateTime.now().toIso8601String(),
    );
    blockedUsers = [blocked, ...blockedUsers];
    emit(BlockUserSuccessState());
    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(id)
          .collection(AppConstants.blockedSubcollection)
          .doc(uid)
          .set(blocked.toFireStore());
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      blockedUsers = blockedUsers.where((user) => user.uid != uid).toList();
      emit(BlockUserErrorState(error.toString()));
      return false;
    }
  }

  /// Removes a block; their ads/requests reappear in my lists.
  Future<bool> unblockUser(String uid) async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty || uid.isEmpty) {
      emit(BlockUserErrorState('Invalid unblock'));
      return false;
    }
    final removed = blockedUsers.where((user) => user.uid == uid).toList();
    blockedUsers = blockedUsers.where((user) => user.uid != uid).toList();
    emit(BlockUserSuccessState());
    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(id)
          .collection(AppConstants.blockedSubcollection)
          .doc(uid)
          .delete();
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      blockedUsers = [...removed, ...blockedUsers];
      emit(BlockUserErrorState(error.toString()));
      return false;
    }
  }

  bool reportSubmitting = false;

  /// Sends one report about an ad or a user. The deterministic
  /// document id + create-once rules mean a second report about the
  /// same target is refused server-side; that refusal is reported
  /// as [ReportSubmitResult.alreadyReportedOrDenied], never as a
  /// fresh success.
  Future<ReportSubmitResult> submitReport({
    required String targetType,
    required String targetId,
    required String targetOwnerId,
    String targetTitle = '',
    required String reason,
    String details = '',
  }) async {
    final id = AppSession.userId;
    if (id == null ||
        id.isEmpty ||
        targetId.isEmpty ||
        targetOwnerId.isEmpty ||
        targetOwnerId == id ||
        !ReportReasons.isValid(reason) ||
        details.trim().length > 500) {
      emit(SubmitReportErrorState('Invalid report'));
      return ReportSubmitResult.failed;
    }
    reportSubmitting = true;
    emit(SubmitReportLoadingState());
    final report = ReportModel(
      id: ReportModel.documentId(
        reporterId: id,
        targetType: targetType,
        targetId: targetId,
      ),
      reporterId: id,
      targetType: targetType,
      targetId: targetId,
      targetOwnerId: targetOwnerId,
      targetTitle: targetTitle.trim(),
      reason: reason,
      details: details.trim(),
      createdAt: DateTime.now().toIso8601String(),
    );
    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.reportsCollection)
          .doc(report.id)
          .set(report.toFireStore());
      reportSubmitting = false;
      emit(SubmitReportSuccessState());
      return ReportSubmitResult.sent;
    } on FirebaseException catch (error) {
      AppLogs.error('operation failed', error);
      reportSubmitting = false;
      emit(SubmitReportErrorState(error.toString()));
      // Reports are admin-read-only, so the client cannot tell a
      // duplicate apart from another permission refusal; both are
      // surfaced with the same honest message.
      return error.code == 'permission-denied'
          ? ReportSubmitResult.alreadyReportedOrDenied
          : ReportSubmitResult.failed;
    } catch (error) {
      AppLogs.error('operation failed', error);
      reportSubmitting = false;
      emit(SubmitReportErrorState(error.toString()));
      return ReportSubmitResult.failed;
    }
  }

  // ---- Phase C admin panel (admin account only) ----

  /// All reports, open first then newest. Admin-only read (rules).
  List<ReportModel> reports = [];
  bool reportsLoading = false;
  String? reportsError;
  String? reportActionId;
  bool adminActionBusy = false;

  int get openReportsCount => reports.where((report) => report.isOpen).length;

  /// Ads the admin hid, from the loaded public list.
  List<AdsModel> get hiddenAds => ads.where((ad) => ad.isHidden).toList();

  Future<void> getReportsData() async {
    if (!isAdmin) {
      reports = [];
      reportsError = 'Admin only';
      emit(GetReportsErrorState('Admin only'));
      return;
    }
    reportsLoading = true;
    reportsError = null;
    emit(GetReportsLoadingState());
    try {
      final value = await FirebaseFirestore.instance
          .collection(AppConstants.reportsCollection)
          .get();
      reports = value.docs
          .map(
            (element) => ReportModel.fromFireStore(element.id, element.data()),
          )
          .toList()
        ..sort((a, b) {
          if (a.isOpen != b.isOpen) return a.isOpen ? -1 : 1;
          return b.createdAt.compareTo(a.createdAt);
        });
      reportsLoading = false;
      emit(GetReportsSuccessState());
    } catch (error) {
      AppLogs.error('operation failed', error);
      reportsLoading = false;
      reportsError = error.toString();
      emit(GetReportsErrorState(error.toString()));
    }
  }

  /// Marks a report reviewed/dismissed (admin only, rules too).
  Future<bool> reviewReport(ReportModel report, String status) async {
    if (!isAdmin ||
        (status != ReportStatus.reviewed && status != ReportStatus.dismissed)) {
      emit(AdminActionErrorState('Admin only'));
      return false;
    }
    reportActionId = report.id;
    emit(GetReportsLoadingState());
    try {
      final now = DateTime.now().toIso8601String();
      await FirebaseFirestore.instance
          .collection(AppConstants.reportsCollection)
          .doc(report.id)
          .update({
        'status': status,
        'reviewedAt': now,
        'reviewedBy': AppSession.userId ?? '',
      });
      reports = reports
          .map(
            (item) => item.id == report.id
                ? item.copyWith(status: status, reviewedAt: now)
                : item,
          )
          .toList();
      reportActionId = null;
      emit(AdminActionSuccessState());
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      reportActionId = null;
      emit(AdminActionErrorState(error.toString()));
      return false;
    }
  }

  /// Hides or unhides an ad (admin only). A hidden ad vanishes from
  /// every public list/search and stays visible to its owner (with
  /// an honest banner) and to the admin. Only `status` and the
  /// moderation stamps change — the rules allow the admin nothing
  /// else on someone else's ad.
  Future<bool> setAdHidden(String adId, {required bool hidden}) async {
    if (!isAdmin || adId.isEmpty) {
      emit(AdminActionErrorState('Admin only'));
      return false;
    }
    adminActionBusy = true;
    emit(GetReportsLoadingState());
    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.adsCollection)
          .doc(adId)
          .update({
        'status': hidden ? 'hidden' : 'available',
        'hiddenAt':
            hidden ? DateTime.now().toIso8601String() : FieldValue.delete(),
        'hiddenBy': hidden ? (AppSession.userId ?? '') : FieldValue.delete(),
      });
      for (final list in [ads, adsNewModel, userAds, favorites]) {
        for (final ad in list) {
          if (ad.adId == adId) {
            ad.status = hidden ? 'hidden' : 'available';
          }
        }
      }
      adminActionBusy = false;
      emit(AdminActionSuccessState());
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      adminActionBusy = false;
      emit(AdminActionErrorState(error.toString()));
      return false;
    }
  }

  /// Category tree for the admin panel: each category with its
  /// sub-categories, loaded fresh (the public lists only keep names).
  List<CategoryMainModel> adminCategories = [];
  Map<String, List<ProductModel>> adminProductsByCategory = {};
  bool adminCategoriesLoading = false;
  String? adminCategoriesError;

  Future<void> getAdminCategoriesData() async {
    if (!isAdmin) {
      adminCategories = [];
      adminProductsByCategory = {};
      adminCategoriesError = 'Admin only';
      emit(GetAdminCategoriesErrorState('Admin only'));
      return;
    }
    adminCategoriesLoading = true;
    adminCategoriesError = null;
    emit(GetAdminCategoriesLoadingState());
    try {
      final firestore = FirebaseFirestore.instance;
      final categoriesValue =
          await firestore.collection(AppConstants.categoriesCollection).get();
      final loadedCategories = <CategoryMainModel>[];
      final loadedProducts = <String, List<ProductModel>>{};
      for (final doc in categoriesValue.docs) {
        loadedCategories.add(
          CategoryMainModel.fromFireStore({
            ...doc.data(),
            'cId': doc.data()['cId'] ?? doc.id,
          }),
        );
        final productsValue = await firestore
            .collection(AppConstants.categoriesCollection)
            .doc(doc.id)
            .collection(AppConstants.productsSubcollection)
            .get();
        loadedProducts[doc.id] = productsValue.docs
            .map(
              (element) => ProductModel.fromFireStore({
                ...element.data(),
                'pId': element.data()['pId'] ?? element.id,
              }),
            )
            .toList();
      }
      adminCategories = loadedCategories;
      adminProductsByCategory = loadedProducts;
      adminCategoriesLoading = false;
      emit(GetAdminCategoriesSuccessState());
    } catch (error) {
      AppLogs.error('operation failed', error);
      adminCategoriesLoading = false;
      adminCategoriesError = error.toString();
      emit(GetAdminCategoriesErrorState(error.toString()));
    }
  }

  /// Creates or renames a category (admin only). A new category
  /// gets a fresh document id stored back as `cId`, matching the
  /// seed shape. Existing ads keep their stored category name.
  Future<bool> saveCategory({
    String? categoryId,
    required String name,
    String nameEn = '',
  }) async {
    if (!isAdmin || name.trim().isEmpty || name.trim().length > 80) {
      emit(AdminActionErrorState('Invalid category'));
      return false;
    }
    adminActionBusy = true;
    emit(GetAdminCategoriesLoadingState());
    try {
      final collection = FirebaseFirestore.instance.collection(
        AppConstants.categoriesCollection,
      );
      if (categoryId == null || categoryId.isEmpty) {
        final ref = collection.doc();
        await ref.set({
          'name': name.trim(),
          'nameEn': nameEn.trim(),
          'cId': ref.id,
          'image': '',
        });
      } else {
        await collection.doc(categoryId).update({
          'name': name.trim(),
          'nameEn': nameEn.trim(),
        });
      }
      adminActionBusy = false;
      emit(AdminActionSuccessState());
      await getAdminCategoriesData();
      getCategoryData();
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      adminActionBusy = false;
      emit(AdminActionErrorState(error.toString()));
      return false;
    }
  }

  /// Deletes a category and its sub-categories (admin only).
  /// Sub-categories go first so no orphan products remain.
  Future<bool> deleteCategory(String categoryId) async {
    if (!isAdmin || categoryId.isEmpty) {
      emit(AdminActionErrorState('Admin only'));
      return false;
    }
    adminActionBusy = true;
    emit(GetAdminCategoriesLoadingState());
    try {
      final firestore = FirebaseFirestore.instance;
      final categoryRef = firestore
          .collection(AppConstants.categoriesCollection)
          .doc(categoryId);
      final products = await categoryRef
          .collection(AppConstants.productsSubcollection)
          .get();
      final batch = firestore.batch();
      for (final product in products.docs) {
        batch.delete(product.reference);
      }
      batch.delete(categoryRef);
      await batch.commit();
      adminActionBusy = false;
      emit(AdminActionSuccessState());
      await getAdminCategoriesData();
      getCategoryData();
      getDataPro();
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      adminActionBusy = false;
      emit(AdminActionErrorState(error.toString()));
      return false;
    }
  }

  /// Creates or renames a sub-category inside [categoryId].
  Future<bool> saveProduct({
    required String categoryId,
    String? productId,
    required String name,
    String nameEn = '',
  }) async {
    if (!isAdmin ||
        categoryId.isEmpty ||
        name.trim().isEmpty ||
        name.trim().length > 80) {
      emit(AdminActionErrorState('Invalid sub-category'));
      return false;
    }
    adminActionBusy = true;
    emit(GetAdminCategoriesLoadingState());
    try {
      final collection = FirebaseFirestore.instance
          .collection(AppConstants.categoriesCollection)
          .doc(categoryId)
          .collection(AppConstants.productsSubcollection);
      if (productId == null || productId.isEmpty) {
        final ref = collection.doc();
        await ref.set({
          'name': name.trim(),
          'nameEn': nameEn.trim(),
          'pId': ref.id,
          'image': '',
        });
      } else {
        await collection.doc(productId).update({
          'name': name.trim(),
          'nameEn': nameEn.trim(),
        });
      }
      adminActionBusy = false;
      emit(AdminActionSuccessState());
      await getAdminCategoriesData();
      getDataPro();
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      adminActionBusy = false;
      emit(AdminActionErrorState(error.toString()));
      return false;
    }
  }

  /// Deletes one sub-category (admin only).
  Future<bool> deleteProduct(String categoryId, String productId) async {
    if (!isAdmin || categoryId.isEmpty || productId.isEmpty) {
      emit(AdminActionErrorState('Admin only'));
      return false;
    }
    adminActionBusy = true;
    emit(GetAdminCategoriesLoadingState());
    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.categoriesCollection)
          .doc(categoryId)
          .collection(AppConstants.productsSubcollection)
          .doc(productId)
          .delete();
      adminActionBusy = false;
      emit(AdminActionSuccessState());
      await getAdminCategoriesData();
      getDataPro();
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      adminActionBusy = false;
      emit(AdminActionErrorState(error.toString()));
      return false;
    }
  }

  // ---- Phase D: push registration, notification settings,
  // ---- smart matching and saved searches ----

  bool _adsLoaded = false;
  bool _myAdsLoaded = false;
  bool _notificationsLoaded = false;
  bool _blockedLoaded = false;
  bool _savedSearchesLoaded = false;
  bool _discoveryCheckRunning = false;

  /// Set by `main` so a push/local-notification tap can navigate.
  void Function(PushPayload payload)? onPushTap;

  PushNotificationService? _pushService;
  bool _pushRegistrationStarted = false;

  /// Last known FCM authorization status name (`authorized`,
  /// `denied`, `provisional`, `notDetermined`, `unsupported`,
  /// `error`), shown honestly in the profile settings.
  String pushPermissionStatus = 'notDetermined';

  NotificationPreferences get notificationPreferences =>
      userModel?.notificationPreferences ?? const NotificationPreferences();

  PushNotificationService get _push => _pushService ??= PushNotificationService(
        onTap: (payload) => onPushTap?.call(payload),
        onToken: _saveFcmToken,
        isTypeEnabled: (type) => notificationPreferences.allowsType(type),
      );

  /// Requests notification permission and stores this device's FCM
  /// token on `users/{uid}.fcmTokens`. Idempotent; a guest session
  /// initializes listeners only and defers the permission prompt
  /// until sign-in (getUserData calls this again). Receiving only:
  /// no push is ever sent from the client (see
  /// PushNotificationService and the README).
  Future<void> ensurePushRegistration() async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty) {
      await _push.initialize();
      return;
    }
    if (_pushRegistrationStarted) return;
    _pushRegistrationStarted = true;
    pushPermissionStatus = await _push.requestPermissionAndRegister();
    _emitIfOpen(PushRegistrationChangedState());
  }

  Future<void> _saveFcmToken(String token) async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty || token.isEmpty) return;
    try {
      final known = userModel?.fcmTokens ?? const <String>[];
      final ref = FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(id);
      if (known.contains(token)) {
        await ref.update({
          'fcmTokenUpdatedAt': DateTime.now().toIso8601String(),
        });
        return;
      }
      if (known.length >= 10) {
        // Cap stored devices: keep the newest nine plus this one.
        final trimmed = [...known.sublist(known.length - 9), token];
        await ref.update({
          'fcmTokens': trimmed,
          'fcmTokenUpdatedAt': DateTime.now().toIso8601String(),
        });
        userModel?.fcmTokens = trimmed;
      } else {
        await ref.update({
          'fcmTokens': FieldValue.arrayUnion([token]),
          'fcmTokenUpdatedAt': DateTime.now().toIso8601String(),
        });
        userModel?.fcmTokens = [...known, token];
      }
    } catch (error) {
      AppLogs.error('fcm token save failed', error);
    }
  }

  /// Removes this device's token before sign-out so a future sender
  /// never pushes my alerts to a signed-out device.
  Future<void> removeCurrentPushToken() async {
    final id = AppSession.userId;
    final token = _pushService?.currentToken;
    _pushRegistrationStarted = false;
    if (id == null || id.isEmpty || token == null || token.isEmpty) return;
    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(id)
          .update({
        'fcmTokens': FieldValue.arrayRemove([token]),
      });
      userModel?.fcmTokens.remove(token);
    } catch (error) {
      AppLogs.error('fcm token remove failed', error);
    }
  }

  /// Toggles one notification category. Optimistic locally, rolled
  /// back if Firestore rejects the write. Foreground push display
  /// and match/saved-search alert generation respect this at once.
  Future<void> updateNotificationPreference(
    NotificationCategory category,
    bool value,
  ) async {
    final id = AppSession.userId;
    final user = userModel;
    if (id == null || id.isEmpty || user == null) {
      emit(NotificationPreferencesErrorState('No signed-in user'));
      return;
    }
    final previous = user.notificationPreferences;
    user.notificationPreferences = previous.withCategory(category, value);
    emit(NotificationPreferencesChangedState());
    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(id)
          .update({'notificationPreferences.${category.name}': value});
    } catch (error) {
      AppLogs.error('operation failed', error);
      user.notificationPreferences = previous;
      emit(NotificationPreferencesErrorState(error.toString()));
    }
  }

  /// Reciprocal matches for my available ads, strongest first.
  List<SmartMatch> get smartMatches => SmartMatching.findMatches(
        myAds: userAds,
        allAds: ads,
        viewerId: AppSession.userId,
        blockedIds: blockedIds,
      );

  List<SavedSearchModel> savedSearches = [];
  bool savedSearchesLoading = false;
  String? savedSearchesError;
  bool savedSearchSaving = false;

  Future<void> getSavedSearchesData() async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty) {
      savedSearches = [];
      emit(GetSavedSearchesSuccessState());
      return;
    }
    savedSearchesLoading = true;
    savedSearchesError = null;
    emit(GetSavedSearchesLoadingState());
    try {
      final value = await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(id)
          .collection(AppConstants.savedSearchesSubcollection)
          .get();
      savedSearches = value.docs
          .map(
            (element) =>
                SavedSearchModel.fromFireStore(element.id, element.data()),
          )
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      savedSearchesLoading = false;
      _savedSearchesLoaded = true;
      emit(GetSavedSearchesSuccessState());
      checkDiscoveryAlerts();
    } catch (error) {
      AppLogs.error('operation failed', error);
      savedSearchesLoading = false;
      savedSearchesError = error.toString();
      emit(GetSavedSearchesErrorState(error.toString()));
    }
  }

  /// Saves the current search-screen criteria. Returns false when
  /// there is nothing to save, the same search already exists, or
  /// the write fails. Existing matching ads are seeded as already
  /// notified, so saving never alerts about old ads.
  Future<bool> saveCurrentSearch() async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty) {
      emit(SaveSearchErrorState('No signed-in user'));
      return false;
    }
    final draft = SavedSearchModel(
      id: '',
      query: adsSearchQuery.trim(),
      categoryName: adsCategoryFilter ?? '',
      cityId: adsCityFilter ?? '',
      condition: adsConditionFilter ?? '',
      createdAt: DateTime.now().toIso8601String(),
    );
    if (!draft.hasCriteria) {
      emit(SaveSearchErrorState('Empty search'));
      return false;
    }
    if (savedSearches.any(draft.sameCriteriaAs)) {
      emit(SaveSearchErrorState('Duplicate search'));
      return false;
    }
    savedSearchSaving = true;
    emit(GetSavedSearchesLoadingState());
    try {
      final seeded = draft.copyWith(
        notifiedAdIds: SavedSearchModel.seedNotifiedIds(
          draft,
          ads,
          viewerId: id,
          blockedIds: blockedIds,
        ),
      );
      final ref = FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(id)
          .collection(AppConstants.savedSearchesSubcollection)
          .doc();
      await ref.set(seeded.toFireStore());
      savedSearches = [
        SavedSearchModel(
          id: ref.id,
          query: seeded.query,
          categoryName: seeded.categoryName,
          cityId: seeded.cityId,
          condition: seeded.condition,
          createdAt: seeded.createdAt,
          notifiedAdIds: seeded.notifiedAdIds,
        ),
        ...savedSearches,
      ];
      savedSearchSaving = false;
      emit(SaveSearchSuccessState());
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      savedSearchSaving = false;
      emit(SaveSearchErrorState(error.toString()));
      return false;
    }
  }

  Future<bool> deleteSavedSearch(SavedSearchModel search) async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty || search.id.isEmpty) {
      emit(DeleteSavedSearchErrorState('Invalid saved search'));
      return false;
    }
    savedSearches =
        savedSearches.where((item) => item.id != search.id).toList();
    emit(DeleteSavedSearchSuccessState());
    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(id)
          .collection(AppConstants.savedSearchesSubcollection)
          .doc(search.id)
          .delete();
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      savedSearches = [search, ...savedSearches];
      emit(DeleteSavedSearchErrorState(error.toString()));
      return false;
    }
  }

  /// Applies a saved search to the search screen filters.
  void applySavedSearch(SavedSearchModel search) {
    adsSearchQuery = search.query;
    adsCategoryFilter =
        search.categoryName.isEmpty ? null : search.categoryName;
    adsCityFilter = search.cityId.isEmpty ? null : search.cityId;
    adsConditionFilter = search.condition.isEmpty ? null : search.condition;
    adsCashFilter = null;
    emit(AdsSearchChangedState());
  }

  /// Creates in-app alerts for newly seen smart matches and new
  /// saved-search hits. Runs when ads/my-ads/saved-searches finish
  /// loading or refresh; a no-op until everything it needs has
  /// loaded once, while another check is running, for guests, or
  /// when the user turned match alerts off (nothing is marked seen
  /// then, so re-enabling alerts about what is still new).
  ///
  /// No-repeat guarantees: match alerts use the deterministic
  /// notification id `match_{myAdId}_{theirAdId}` and are skipped
  /// when that id already exists in my inbox; saved-search alerts
  /// use `savedsearch_{searchId}_{adId}` plus the search's
  /// `notifiedAdIds` ledger.
  Future<void> checkDiscoveryAlerts() async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty || _discoveryCheckRunning) return;
    if (!_adsLoaded ||
        !_myAdsLoaded ||
        !_notificationsLoaded ||
        !_blockedLoaded ||
        !_savedSearchesLoaded) {
      return;
    }
    if (!notificationPreferences.matches) return;
    _discoveryCheckRunning = true;
    try {
      final firestore = FirebaseFirestore.instance;
      final inbox = firestore
          .collection(AppConstants.usersCollection)
          .doc(id)
          .collection(AppConstants.notificationsSubcollection);
      final existingIds = notifications.map((item) => item.id).toSet();
      var created = 0;
      final now = DateTime.now().toIso8601String();

      final freshMatches = SmartMatching.newMatches(
        smartMatches,
        existingIds,
      ).take(20);
      for (final match in freshMatches) {
        final notification = NotificationModel(
          id: match.notificationId,
          title: 'مطابقة ذكية جديدة',
          body: '«${match.theirAd.name}» ممكن يتبدّل مع '
              '«${match.myAd.name}» — كل واحد فيكم عايز اللي عند التاني',
          type: 'smart_match',
          adId: match.theirAd.adId,
          senderId: id,
          createdAt: now,
        );
        await inbox.doc(notification.id).set(notification.toFireStore());
        created++;
      }

      for (final search in [...savedSearches]) {
        final hits = search
            .newMatchingAds(ads, viewerId: id, blockedIds: blockedIds)
            .take(5)
            .toList();
        if (hits.isEmpty) continue;
        for (final ad in hits) {
          final notificationId = 'savedsearch_${search.id}_${ad.adId}';
          if (!existingIds.contains(notificationId)) {
            final notification = NotificationModel(
              id: notificationId,
              title: 'إعلان جديد يطابق بحثك المحفوظ',
              body: '«${ad.name}» نزل وبيطابق بحثك المحفوظ',
              type: 'saved_search',
              adId: ad.adId,
              senderId: id,
              createdAt: now,
            );
            await inbox.doc(notificationId).set(notification.toFireStore());
            created++;
          }
        }
        final updated = search.copyWith(
          notifiedAdIds: [
            ...search.notifiedAdIds,
            ...hits.map((ad) => ad.adId),
          ],
        );
        await firestore
            .collection(AppConstants.usersCollection)
            .doc(id)
            .collection(AppConstants.savedSearchesSubcollection)
            .doc(search.id)
            .update({'notifiedAdIds': updated.toFireStore()['notifiedAdIds']});
        savedSearches = savedSearches
            .map((item) => item.id == search.id ? updated : item)
            .toList();
      }

      if (created > 0) {
        _emitIfOpen(DiscoveryAlertsCheckedState());
        await getNotificationsData();
      }
    } catch (error) {
      AppLogs.error('discovery alerts check failed', error);
    } finally {
      _discoveryCheckRunning = false;
    }
  }

  // ---- Phase F: account deletion ----

  bool accountDeleting = false;

  /// True when Firebase Auth will probably demand the password
  /// again before deleting the account (sign-in older than
  /// [accountDeletionReauthWindow]), so the UI can ask up front
  /// instead of after the data is already gone.
  bool get accountDeletionNeedsPassword => accountDeletionNeedsReauth(
        lastSignInTime:
            FirebaseAuth.instance.currentUser?.metadata.lastSignInTime,
        now: DateTime.now(),
      );

  /// Deletes my account and my data, in the safe order documented
  /// in `account_deletion.dart`: pending requests cancelled/
  /// rejected, my ads, my subcollections (favorites, saved
  /// searches, blocked, notifications), my profile document, and
  /// only then the Firebase Auth account. Every stage re-queries,
  /// so retrying after a partial failure or a
  /// `requires-recent-login` simply resumes where it stopped.
  ///
  /// When [password] is supplied it is verified (re-authentication)
  /// BEFORE anything is deleted, so a wrong password deletes
  /// nothing. Without it, a stale sign-in surfaces as
  /// [AccountDeletionStatus.needsReauth] after the data stages —
  /// the UI then asks for the password and calls this again.
  ///
  /// Shared records stay, honestly: accepted/completed requests,
  /// chats/messages, completed-swap records and ratings remain as
  /// the other party's history, reports I filed remain for the
  /// admin, favorite snapshots of my ads remain in other users'
  /// lists, and Cloudinary photos cannot be deleted unsigned.
  Future<AccountDeletionResult> deleteAccount({String? password}) async {
    final authUser = FirebaseAuth.instance.currentUser;
    final uid = AppSession.userId ?? authUser?.uid;
    if (authUser == null || uid == null || uid.isEmpty || authUser.uid != uid) {
      return const AccountDeletionResult(AccountDeletionStatus.noSession);
    }
    if (accountDeleting) {
      return const AccountDeletionResult(AccountDeletionStatus.partialFailure);
    }
    accountDeleting = true;
    _emitIfOpen(DeleteAccountLoadingState());
    var stage = AccountDeletionStage.requests;
    try {
      if (password != null && password.isNotEmpty) {
        final email = authUser.email;
        if (email == null || email.isEmpty) {
          accountDeleting = false;
          _emitIfOpen(DeleteAccountErrorState('No email on account'));
          return const AccountDeletionResult(
            AccountDeletionStatus.partialFailure,
            failedStage: AccountDeletionStage.auth,
          );
        }
        try {
          await authUser.reauthenticateWithCredential(
            EmailAuthProvider.credential(email: email, password: password),
          );
        } on FirebaseAuthException catch (error) {
          accountDeleting = false;
          if (error.code == 'wrong-password' ||
              error.code == 'invalid-credential' ||
              error.code == 'invalid-login-credentials') {
            _emitIfOpen(DeleteAccountErrorState(error.code));
            return const AccountDeletionResult(
              AccountDeletionStatus.wrongPassword,
            );
          }
          rethrow;
        }
      }

      final firestore = FirebaseFirestore.instance;
      final requestsCollection = firestore.collection(
        AppConstants.swapRequestsCollection,
      );

      // Stage 1: pending requests. Three queries (sender, receiver,
      // chain participant) merged by id; the pure plan orders my
      // cancellations/rejections before broken-chain-leg cancels,
      // and each group commits separately so a chain leg is only
      // cancelled once its sibling is really broken on the server.
      final requestDocs = <String, Map<String, dynamic>>{};
      for (final query in [
        requestsCollection.where('senderId', isEqualTo: uid),
        requestsCollection.where('receiverId', isEqualTo: uid),
        requestsCollection.where('chainParticipantIds', arrayContains: uid),
      ]) {
        final snapshot = await query.get();
        for (final doc in snapshot.docs) {
          requestDocs[doc.id] = doc.data();
        }
      }
      final plan = planRequestActions(
        uid: uid,
        requests: [
          for (final entry in requestDocs.entries)
            DeletionRequestInfo(
              id: entry.key,
              senderId: entry.value['senderId']?.toString() ?? '',
              receiverId: entry.value['receiverId']?.toString() ?? '',
              status: entry.value['status']?.toString() ?? '',
              chainId: entry.value['chainId']?.toString() ?? '',
              chainSiblingRequestId:
                  entry.value['chainSiblingRequestId']?.toString() ?? '',
              chainParticipantIds: [
                for (final id in (entry.value['chainParticipantIds'] as List? ??
                    const []))
                  id.toString(),
              ],
            ),
        ],
      );
      final now = DateTime.now().toIso8601String();
      for (final group in [
        plan
            .where(
              (action) =>
                  action.action != RequestDeletionAction.cancelBrokenChainLeg,
            )
            .toList(),
        plan
            .where(
              (action) =>
                  action.action == RequestDeletionAction.cancelBrokenChainLeg,
            )
            .toList(),
      ]) {
        for (final batchActions in deletionBatches(group)) {
          final batch = firestore.batch();
          for (final action in batchActions) {
            batch.update(requestsCollection.doc(action.requestId), {
              'status': action.newStatus,
              'updatedAt': now,
            });
          }
          await batch.commit();
        }
      }

      // Stage 2: my ads (owner-only delete in the rules).
      stage = AccountDeletionStage.ads;
      final myAds = await firestore
          .collection(AppConstants.adsCollection)
          .where('iD', isEqualTo: uid)
          .get();
      for (final docs in deletionBatches(myAds.docs)) {
        final batch = firestore.batch();
        for (final doc in docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }

      // Stage 3: everything under users/{uid}. Firestore does not
      // cascade, so each subcollection is emptied explicitly.
      stage = AccountDeletionStage.subcollections;
      final userRef =
          firestore.collection(AppConstants.usersCollection).doc(uid);
      for (final subcollection in [
        AppConstants.favoritesSubcollection,
        AppConstants.savedSearchesSubcollection,
        AppConstants.blockedSubcollection,
        AppConstants.notificationsSubcollection,
      ]) {
        final snapshot = await userRef.collection(subcollection).get();
        for (final docs in deletionBatches(snapshot.docs)) {
          final batch = firestore.batch();
          for (final doc in docs) {
            batch.delete(doc.reference);
          }
          await batch.commit();
        }
      }

      // Stage 4: the profile document (name/phone/photo, FCM
      // tokens, notification preferences).
      stage = AccountDeletionStage.profile;
      await userRef.delete();

      // Stage 5: the Auth account itself, last. A stale sign-in
      // throws requires-recent-login; the data is already gone and
      // only the login remains, so the UI asks for the password
      // and retries — stages 1-4 then find nothing left.
      stage = AccountDeletionStage.auth;
      try {
        await authUser.delete();
      } on FirebaseAuthException catch (error) {
        if (error.code == 'requires-recent-login') {
          accountDeleting = false;
          _emitIfOpen(DeleteAccountErrorState(error.code));
          return const AccountDeletionResult(AccountDeletionStatus.needsReauth);
        }
        rethrow;
      }

      // Gone. Clear the local session and every account-scoped
      // list so nothing of the deleted account lingers on screen.
      await CachingHelper.remove(AppConstants.userIdCacheKey);
      AppSession.clear();
      _clearDeletedAccountLocalState(uid);
      accountDeleting = false;
      _emitIfOpen(DeleteAccountSuccessState());
      return const AccountDeletionResult(AccountDeletionStatus.success);
    } catch (error) {
      AppLogs.error('account deletion failed at $stage', error);
      accountDeleting = false;
      _emitIfOpen(DeleteAccountErrorState(error.toString()));
      return AccountDeletionResult(
        AccountDeletionStatus.partialFailure,
        failedStage: stage,
      );
    }
  }

  void _clearDeletedAccountLocalState(String uid) {
    userModel = null;
    userAds = [];
    ads.removeWhere((ad) => ad.iD == uid);
    adsNewModel.removeWhere((ad) => ad.iD == uid);
    favorites = [];
    favoriteIds = {};
    notifications = [];
    incomingSwapRequests = [];
    outgoingSwapRequests = [];
    chainSwapRequests = [];
    chats = [];
    chatMessages = [];
    openChatRequestId = null;
    blockedUsers = [];
    savedSearches = [];
    userStatsById.remove(uid);
    userStatsErrorIds.remove(uid);
    _pushRegistrationStarted = false;
    _adsLoaded = false;
    _myAdsLoaded = false;
    _notificationsLoaded = false;
    _blockedLoaded = false;
    _savedSearchesLoaded = false;
  }

  @override
  Future<void> close() async {
    await _chatsSubscription?.cancel();
    await _messagesSubscription?.cancel();
    await _pushService?.dispose();
    return super.close();
  }
}
