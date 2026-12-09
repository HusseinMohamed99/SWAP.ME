import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/catalog/data/model/category_model.dart';
import 'package:swap_me/features/catalog/data/model/product_model.dart';

/// Arguments passed between the category, product and ads screens.
/// Only [categoryMainModel] is always present; the rest are filled in
/// as the user drills down, so screens must handle them being null.
class ScreenArgs {
  final CategoryMainModel categoryMainModel;
  final ProductModel? productModel;
  final AdsModel? adsModel;

  /// Which ad photo the full-screen gallery opens on.
  final int imageIndex;

  const ScreenArgs({
    required this.categoryMainModel,
    this.productModel,
    this.adsModel,
    this.imageIndex = 0,
  });
}
