import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/catalog/data/model/category_model.dart';
import 'package:swap_me/features/catalog/data/model/product_model.dart';
import 'package:swap_me/features/auth/data/model/user_model.dart';
import 'package:swap_me/features/ads/data/ads_filter.dart';
import 'package:swap_me/features/notifications/data/model/notification_model.dart';
import 'package:swap_me/features/swap_requests/data/model/swap_request_model.dart';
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
          .map((element) =>
              AdsModel.fromFireStore({...element.data(), 'adId': element.id}))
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
          .map((element) =>
              AdsModel.fromFireStore({...element.data(), 'adId': element.id}))
          .toList();
      emit(GetMyAdsDataSuccessState());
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
          emit(AdImagesUploadProgressState(
            imagesUploadedCount,
            imagesUploadTotal,
          ));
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
  }) async {
    final owner = userModel;
    if (owner == null ||
        imageItems.isEmpty ||
        imageItems.length > CloudinaryImageService.maxImagesPerAd) {
      emit(CreateAdsErrorState('Invalid ad or photos'));
      return false;
    }
    emit(CreateAdsLoadingState());
    try {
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
      );
      await docRef.set(model.toFireStore());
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

  // ---- Phase 4: swap requests, ad status, edit/delete my ads ----

  /// Swap requests addressed to me and sent by me, newest first
  /// (sorted locally so no composite index is needed).
  List<SwapRequestModel> incomingSwapRequests = [];
  List<SwapRequestModel> outgoingSwapRequests = [];
  bool swapRequestsLoading = false;
  String? swapRequestsError;
  bool swapRequestSending = false;
  String? swapRequestRespondingId;

  int get pendingIncomingSwapRequestsCount =>
      incomingSwapRequests.where((item) => item.isPending).length;

  Future<void> getSwapRequestsData() async {
    final id = AppSession.userId;
    if (id == null || id.isEmpty) {
      incomingSwapRequests = [];
      outgoingSwapRequests = [];
      emit(GetSwapRequestsSuccessState());
      return;
    }
    swapRequestsLoading = true;
    swapRequestsError = null;
    emit(GetSwapRequestsLoadingState());
    try {
      final collection = FirebaseFirestore.instance
          .collection(AppConstants.swapRequestsCollection);
      final incoming =
          await collection.where('receiverId', isEqualTo: id).get();
      final outgoing = await collection.where('senderId', isEqualTo: id).get();
      incomingSwapRequests = incoming.docs
          .map((element) =>
              SwapRequestModel.fromFireStore(element.id, element.data()))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      outgoingSwapRequests = outgoing.docs
          .map((element) =>
              SwapRequestModel.fromFireStore(element.id, element.data()))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      swapRequestsLoading = false;
      emit(GetSwapRequestsSuccessState());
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
        offeredAd.isSwapped) {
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
      if (next == SwapRequestStatus.accepted) {
        final batch = firestore.batch();
        for (final adId in [request.senderAdId, request.receiverAdId]) {
          batch.update(
            firestore.collection(AppConstants.adsCollection).doc(adId),
            {'status': 'swapped', 'swapRequestId': request.id},
          );
        }
        await batch.commit();
        _markAdsSwappedLocally(request);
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
        SwapRequestStatus.pending => ('', ''),
      };
      if (title.isNotEmpty) {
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
      incomingSwapRequests = incomingSwapRequests
          .map((item) => item.id == request.id ? updated : item)
          .toList();
      outgoingSwapRequests = outgoingSwapRequests
          .map((item) => item.id == request.id ? updated : item)
          .toList();
      swapRequestRespondingId = null;
      emit(RespondSwapRequestSuccessState());
      return true;
    } catch (error) {
      AppLogs.error('operation failed', error);
      swapRequestRespondingId = null;
      emit(RespondSwapRequestErrorState(error.toString()));
      return false;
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

  Future<void> _notifyUser({
    required String receiverId,
    required String senderId,
    required String type,
    required String adId,
    required String title,
    required String body,
  }) async {
    final notification = NotificationModel(
      id: '',
      title: title,
      body: body,
      type: type,
      adId: adId,
      senderId: senderId,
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
  }) async {
    final id = AppSession.userId;
    if (id == null ||
        id.isEmpty ||
        ad.adId.isEmpty ||
        ad.iD != id ||
        imageItems.isEmpty ||
        imageItems.length > CloudinaryImageService.maxImagesPerAd) {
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
      });
      ad
        ..image = urls.first
        ..images = urls
        ..name = name.trim()
        ..desc = desc.trim()
        ..categoryName = categoryName
        ..productName = productName
        ..swapCategoryName = swapCategoryName
        ..swapProductName = swapProductName;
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
}
