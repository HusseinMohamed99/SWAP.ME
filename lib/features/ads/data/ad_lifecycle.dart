import 'dart:convert';

import 'package:swap_me/features/ads/data/model/ads_model.dart';

/// Ad expiry: an ad lives [lifetimeDays] from publication (or from
/// its last renewal), then it disappears from browsing, search and
/// matching until the owner renews it from My Ads. Pure logic,
/// unit-tested without Firebase.
///
/// Legacy ads published before `expiresAt` existed are treated as
/// expiring [lifetimeDays] after their `dateTime`, so old ads age
/// out honestly instead of living forever. An ad whose dates do
/// not parse at all is never treated as expired (we do not hide
/// content on a guess).
abstract final class AdExpiry {
  static const int lifetimeDays = 30;

  /// The expiry stamp for an ad created/renewed at [from].
  static DateTime expiryFrom(DateTime from) =>
      from.add(const Duration(days: lifetimeDays));

  /// Effective expiry of [ad]: the stored `expiresAt` when it
  /// parses, else `dateTime + lifetimeDays` for legacy ads, else
  /// null (unknown age).
  static DateTime? effectiveExpiry(AdsModel ad) {
    final stored = DateTime.tryParse(ad.expiresAt);
    if (stored != null) return stored;
    final created = DateTime.tryParse(ad.dateTime);
    if (created == null) return null;
    return expiryFrom(created);
  }

  static bool isExpired(AdsModel ad, DateTime now) {
    final expiry = effectiveExpiry(ad);
    return expiry != null && !now.isBefore(expiry);
  }

  /// The `expiresAt` value a renewal writes: [lifetimeDays] from
  /// the moment of renewal, regardless of how long ago it expired.
  static String renewedExpiresAt(DateTime now) =>
      expiryFrom(now).toIso8601String();
}

/// Local draft of the add-ad form (text fields + category/meta
/// selections; photos are deliberately not drafted — picked files
/// may not survive an app restart). Pure encode/decode so the
/// round-trip is unit-testable; persistence is the cubit's job
/// via `CachingHelper`.
class AdDraft {
  const AdDraft({
    this.name = '',
    this.desc = '',
    this.productName = '',
    this.categoryName = '',
    this.swapProductName = '',
    this.swapCategoryName = '',
    this.cityId = '',
    this.area = '',
    this.condition = '',
    this.cashDifferenceMode = '',
    this.cashAmountText = '',
    this.coordinatesText = '',
  });

  final String name;
  final String desc;
  final String productName;
  final String categoryName;
  final String swapProductName;
  final String swapCategoryName;
  final String cityId;
  final String area;
  final String condition;
  final String cashDifferenceMode;
  final String cashAmountText;
  final String coordinatesText;

  bool get isEmpty => [
        name,
        desc,
        productName,
        categoryName,
        swapProductName,
        swapCategoryName,
        cityId,
        area,
        condition,
        cashAmountText,
        coordinatesText,
      ].every((value) => value.trim().isEmpty);

  Map<String, String> toJson() => {
        'name': name,
        'desc': desc,
        'productName': productName,
        'categoryName': categoryName,
        'swapProductName': swapProductName,
        'swapCategoryName': swapCategoryName,
        'cityId': cityId,
        'area': area,
        'condition': condition,
        'cashDifferenceMode': cashDifferenceMode,
        'cashAmountText': cashAmountText,
        'coordinatesText': coordinatesText,
      };

  String encode() => jsonEncode(toJson());

  /// Tolerant decode: null/blank/corrupt input is simply no draft.
  static AdDraft? tryDecode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      String field(String key) => decoded[key]?.toString() ?? '';
      final draft = AdDraft(
        name: field('name'),
        desc: field('desc'),
        productName: field('productName'),
        categoryName: field('categoryName'),
        swapProductName: field('swapProductName'),
        swapCategoryName: field('swapCategoryName'),
        cityId: field('cityId'),
        area: field('area'),
        condition: field('condition'),
        cashDifferenceMode: field('cashDifferenceMode'),
        cashAmountText: field('cashAmountText'),
        coordinatesText: field('coordinatesText'),
      );
      return draft.isEmpty ? null : draft;
    } catch (_) {
      return null;
    }
  }
}
