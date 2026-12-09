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

  List<String> titles = [
    'الأقسام',
    'تنبيهاتي',
    'إعلاناتي',
    'حسابي',
  ];

  void changeBottomNav(int index) {
    currentIndex = index;
    if (index == 0) {
      getCategoryData();
      getMyAdsData(userModel?.uId ?? AppSession.userId);
    }
    if (index == 2) {
      getMyAdsData(userModel?.uId ?? AppSession.userId);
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

  IconData suffix = Icons.visibility_outlined;
  bool isPassword = true;

  void showPassword() {
    isPassword = !isPassword;
    suffix =
        isPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined;
    emit(ShowPasswordState());
  }

  List<CategoryMainModel> category = [];

  Future<void> getCategoryData() async {
    final result = await safeCall(
      () => FirebaseFirestore.instance
          .collection(AppConstants.categoriesCollection)
          .get(),
    );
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
      failure: (error) => emit(GetCategoryDataErrorState(error.message)),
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

  Future<void> getAdsData() async {
    final result = await safeCall(
      () => FirebaseFirestore.instance
          .collection(AppConstants.adsCollection)
          .get(),
    );
    result.when(
      success: (value) {
        ads = value.docs
            .map((element) => AdsModel.fromFireStore(element.data()))
            .toList();
        emit(GetAdsDataSuccessState());
      },
      failure: (error) => emit(GetAdsDataErrorState(error.message)),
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
    final model = AdsModel(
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
    FirebaseFirestore.instance
        .collection(AppConstants.adsCollection)
        .add(model.toFireStore())
        .then((value) {
      emit(CreateAdsSuccessState());
      getMyAdsData(owner.uId);
    }).catchError((Object error) {
      AppLogs.error('operation failed', error);
      emit(CreateAdsErrorState());
    });
  }

  void removePostImage() {
    adsImagePicked = null;
    emit(RemoveAdsImageSuccessState());
  }
}
