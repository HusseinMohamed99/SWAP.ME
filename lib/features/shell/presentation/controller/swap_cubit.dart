import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/catalog/data/model/category_model.dart';
import 'package:swap_me/features/catalog/data/model/product_model.dart';
import 'package:swap_me/features/auth/data/model/user_model.dart';
import 'package:swap_me/features/ads/data/ads_filter.dart';
import 'package:swap_me/features/notifications/data/model/notification_model.dart';
import 'package:swap_me/features/catalog/presentation/views/home_view.dart';
import 'package:swap_me/features/ads/presentation/views/my_ads_view.dart';
import 'package:swap_me/features/notifications/presentation/views/notifications_view.dart';
import 'package:swap_me/features/profile/presentation/views/profile_view.dart';
import 'package:swap_me/core/helpers/constants/app_constants.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/core/helpers/extensions/string_x.dart';
import 'package:swap_me/core/logs/app_logs.dart';
import 'package:swap_me/core/network/api_result.dart';
import 'package:swap_me/core/auth/app_session.dart';

class SwapCubit extends Cubit<SwapStates> {
  SwapCubit() : super(SwapInitialState());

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
    }
    if (index == 3) {
      getUserData();
      getFavoritesData();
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
            .map((element) => CategoryMainModel.fromFireStore({
                  ...element.data(),
                  // Fall back to the document id when stored cId is absent.
                  'cId': element.data()['cId'] ?? element.id,
                }))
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
          .map((element) => ProductModel.fromFireStore({
                ...element.data(),
                'pId': element.data()['pId'] ?? element.id,
              }))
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
          .map((element) => ProductModel.fromFireStore({
                ...element.data(),
                'pId': element.data()['pId'] ?? element.id,
              }))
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
            .map((element) =>
                AdsModel.fromFireStore({...element.data(), 'adId': element.id}))
            .toList();
        emit(GetAdsDataSuccessState());
      },
      failure: (error) {
        adsError = error.message;
        emit(GetAdsDataErrorState(error.message));
      },
    );
  }

  /// Ads whose product matches the product the user opened.
  List<AdsModel> adsNewModel = [];

  void getADSData(String? productName) {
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
          .map((element) => AdsModel.fromFireStore(element.data()))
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
          .map((element) => AdsModel.fromFireStore(element.data()))
          .toList();
      emit(GetMyAdsDataSuccessState());
    }).catchError((Object error) {
      AppLogs.error('operation failed', error);
      emit(GetMyAdsDataErrorState(error.toString()));
    });
  }

  final picker = ImagePicker();
  File? adsImagePicked;

  Future<void> getAdsImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      adsImagePicked = File(pickedFile.path);
      emit(GetAdsImagePickedSuccessState());
    } else {
      AppLogs.debug('No image selected');
      emit(GetAdsImagePickedErrorState());
    }
  }

  void uploadAdsImage({
    required String name,
    required String desc,
    required String categoryName,
    required String productName,
    String swapCategoryName = '',
    String swapProductName = '',
    required String dateTime,
  }) {
    final image = adsImagePicked;
    if (image == null || userModel == null) {
      emit(CreateAdsErrorState());
      return;
    }
    emit(CreateAdsLoadingState());
    firebase_storage.FirebaseStorage.instance
        .ref()
        .child(
            '${AppConstants.adsImagesFolder}/${Uri.file(image.path).pathSegments.last}')
        .putFile(image)
        .then((value) {
      value.ref.getDownloadURL().then((downloadUrl) {
        createAds(
          name: name,
          image: downloadUrl,
          desc: desc,
          categoryName: categoryName,
          productName: productName,
          swapCategoryName: swapCategoryName,
          swapProductName: swapProductName,
          dateTime: dateTime,
        );
      }).catchError((Object error) {
        AppLogs.error('operation failed', error);
        emit(CreateAdsErrorState());
      });
    }).catchError((Object error) {
      AppLogs.error('operation failed', error);
      emit(CreateAdsErrorState());
    });
  }

  void createAds({
    required String name,
    String? image,
    required String desc,
    required String categoryName,
    required String productName,
    String swapCategoryName = '',
    String swapProductName = '',
    required String dateTime,
  }) {
    final owner = userModel;
    if (owner == null) {
      emit(CreateAdsErrorState());
      return;
    }
    emit(CreateAdsLoadingState());
    final docRef =
        FirebaseFirestore.instance.collection(AppConstants.adsCollection).doc();
    final model = AdsModel(
      adId: docRef.id,
      iD: owner.uId,
      image: image ?? '',
      name: name,
      desc: desc,
      categoryName: categoryName,
      productName: productName,
      swapCategoryName: swapCategoryName,
      swapProductName: swapProductName,
      dateTime: dateTime,
    );
    docRef.set(model.toFireStore()).then((value) {
      emit(CreateAdsSuccessState());
      getMyAdsData(owner.uId);
    }).catchError((Object error) {
      AppLogs.error('operation failed', error);
      emit(CreateAdsErrorState());
    });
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

  /// Ads search text and category filter (null category = all).
  String adsSearchQuery = '';
  String? adsCategoryFilter;

  List<AdsModel> get filteredAds => AdsFilter.filter(
        ads,
        query: adsSearchQuery,
        categoryName: adsCategoryFilter,
      );

  List<String> get adsFilterCategories => AdsFilter.categoriesOf(ads);

  void setAdsSearchQuery(String query) {
    adsSearchQuery = query;
    emit(AdsSearchChangedState());
  }

  void setAdsCategoryFilter(String? categoryName) {
    adsCategoryFilter = categoryName;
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
          .map((element) =>
              AdsModel.fromFireStore({...element.data(), 'adId': element.id}))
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
          .map((element) =>
              NotificationModel.fromFireStore(element.id, element.data()))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      notificationsLoading = false;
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

  void removePostImage() {
    adsImagePicked = null;
    emit(RemoveAdsImageSuccessState());
  }
}
