import 'package:swap_me/features/ads/data/ad_options.dart';
import 'package:swap_me/features/ads/data/discovery.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';

/// Pure search/filter logic for ads, kept out of the cubit so it is
/// unit-testable without Firebase.
abstract final class AdsFilter {
  /// Returns the ads matching [query] and [categoryName].
  ///
  /// - [query] matches (case-insensitively, trimmed) against the ad
  ///   name, description, product name, category name and the wanted
  ///   swap product/category. Empty query matches everything.
  /// - [categoryName] null or empty means "all categories".
  /// - [cityId]/[condition]/[cashDifferenceMode] null or empty mean
  ///   "all"; a legacy ad with an unspecified value never matches a
  ///   specific filter (it is not silently counted as that value).
  static List<AdsModel> filter(
    List<AdsModel> ads, {
    String query = '',
    String? categoryName,
    String? cityId,
    String? condition,
    String? cashDifferenceMode,
    AdsSort sort = AdsSort.newest,
  }) {
    final needle = ArabicSearchNormalizer.normalize(query);
    final category = categoryName?.trim() ?? '';
    final city = cityId?.trim() ?? '';
    final wantedCondition = condition?.trim() ?? '';
    final cashMode = cashDifferenceMode?.trim() ?? '';
    final matches = ads.where((ad) {
      if (category.isNotEmpty && ad.categoryName != category) {
        return false;
      }
      if (city.isNotEmpty && ad.cityId != city) return false;
      if (wantedCondition.isNotEmpty && ad.condition != wantedCondition) {
        return false;
      }
      if (cashMode.isNotEmpty && ad.cashDifferenceMode != cashMode) {
        return false;
      }
      if (needle.isEmpty) return true;
      final haystack = [
        ad.name,
        ad.desc,
        ad.productName,
        ad.categoryName,
        ad.swapProductName,
        ad.swapCategoryName,
        ad.area,
        AdOptions.cityLabel(ad.cityId, 'ar'),
        AdOptions.cityLabel(ad.cityId, 'en'),
      ].join(' ');
      return ArabicSearchNormalizer.normalize(haystack).contains(needle);
    }).toList();
    return AdsSorting.sort(matches, sort);
  }

  /// Distinct category names present in [ads], in first-seen order.
  /// Used for the filter chips so chips never offer an empty category.
  static List<String> categoriesOf(List<AdsModel> ads) {
    final seen = <String>{};
    final result = <String>[];
    for (final ad in ads) {
      final name = ad.categoryName.trim();
      if (name.isNotEmpty && seen.add(name)) result.add(name);
    }
    return result;
  }

  /// Distinct city ids present in [ads], in `AdOptions.cities`
  /// display order, so filter chips never offer an empty city.
  static List<String> citiesOf(List<AdsModel> ads) {
    final present = ads.map((ad) => ad.cityId).toSet();
    return [
      for (final city in AdOptions.cities)
        if (present.contains(city.id)) city.id,
    ];
  }

  /// Distinct condition ids present in [ads], in display order.
  static List<String> conditionsOf(List<AdsModel> ads) {
    final present = ads.map((ad) => ad.condition).toSet();
    return [
      for (final condition in AdOptions.conditions)
        if (present.contains(condition)) condition,
    ];
  }
}
