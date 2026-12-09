import 'package:swap_me/features/ads/data/ads_filter.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';

/// Phase D saved search, stored at
/// `users/{uid}/savedSearches/{id}` (owner-only in the rules).
///
/// The criteria mirror the search screen: free text, category, city
/// and item condition (empty = any). [notifiedAdIds] is the
/// no-repeat ledger: it is seeded with every ad that already matched
/// when the search was saved (so saving never alerts about old ads),
/// and each later alert appends the ad id, so the same ad can never
/// alert twice for the same search. The alert itself also uses the
/// deterministic notification id `savedsearch_{searchId}_{adId}`.
class SavedSearchModel {
  const SavedSearchModel({
    required this.id,
    this.query = '',
    this.categoryName = '',
    this.cityId = '',
    this.condition = '',
    this.createdAt = '',
    this.notifiedAdIds = const [],
  });

  final String id;
  final String query;
  final String categoryName;
  final String cityId;
  final String condition;
  final String createdAt;
  final List<String> notifiedAdIds;

  /// At least one criterion must be set; an all-empty "search" would
  /// alert on every new ad, which is spam, not a saved search.
  bool get hasCriteria =>
      query.trim().isNotEmpty ||
      categoryName.trim().isNotEmpty ||
      cityId.trim().isNotEmpty ||
      condition.trim().isNotEmpty;

  /// Normalized identity of the criteria, for duplicate detection.
  String get criteriaKey => [
        query.trim().toLowerCase(),
        categoryName.trim().toLowerCase(),
        cityId.trim(),
        condition.trim(),
      ].join('|');

  bool sameCriteriaAs(SavedSearchModel other) =>
      criteriaKey == other.criteriaKey;

  /// Whether [ad] should alert for this search: it matches the
  /// criteria, is available and visible to me, is not mine, is not
  /// from a blocked owner, and has not alerted before.
  bool matchesAd(
    AdsModel ad, {
    required String? viewerId,
    required Set<String> blockedIds,
  }) {
    if (!hasCriteria) return false;
    if (ad.adId.isEmpty || notifiedAdIds.contains(ad.adId)) return false;
    if (!ad.isAvailable) return false;
    if (viewerId != null && viewerId.isNotEmpty && ad.iD == viewerId) {
      return false;
    }
    if (blockedIds.contains(ad.iD)) return false;
    return AdsFilter.filter(
      [ad],
      query: query,
      categoryName: categoryName.isEmpty ? null : categoryName,
      cityId: cityId.isEmpty ? null : cityId,
      condition: condition.isEmpty ? null : condition,
    ).isNotEmpty;
  }

  /// Ads from [ads] that should alert now, newest first.
  List<AdsModel> newMatchingAds(
    List<AdsModel> ads, {
    required String? viewerId,
    required Set<String> blockedIds,
  }) {
    return ads
        .where(
          (ad) => matchesAd(ad, viewerId: viewerId, blockedIds: blockedIds),
        )
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  /// Ids of ads matching right now, used to seed [notifiedAdIds] at
  /// save time so existing ads never alert.
  static List<String> seedNotifiedIds(
    SavedSearchModel search,
    List<AdsModel> ads, {
    required String? viewerId,
    required Set<String> blockedIds,
  }) {
    return search
        .newMatchingAds(ads, viewerId: viewerId, blockedIds: blockedIds)
        .map((ad) => ad.adId)
        .toList();
  }

  SavedSearchModel copyWith({List<String>? notifiedAdIds}) {
    return SavedSearchModel(
      id: id,
      query: query,
      categoryName: categoryName,
      cityId: cityId,
      condition: condition,
      createdAt: createdAt,
      notifiedAdIds: notifiedAdIds ?? this.notifiedAdIds,
    );
  }

  factory SavedSearchModel.fromFireStore(
    String id,
    Map<String, dynamic> data,
  ) {
    return SavedSearchModel(
      id: id,
      query: data['query']?.toString() ?? '',
      categoryName: data['categoryName']?.toString() ?? '',
      cityId: data['cityId']?.toString() ?? '',
      condition: data['condition']?.toString() ?? '',
      createdAt: data['createdAt']?.toString() ?? '',
      notifiedAdIds: (data['notifiedAdIds'] as List<dynamic>? ?? const [])
          .map((value) => value.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toFireStore() {
    return {
      'query': query.trim(),
      'categoryName': categoryName.trim(),
      'cityId': cityId.trim(),
      'condition': condition.trim(),
      'createdAt': createdAt,
      // Capped so the document cannot grow without bound; the
      // deterministic notification id is the second dedupe layer.
      'notifiedAdIds': notifiedAdIds.length > 300
          ? notifiedAdIds.sublist(notifiedAdIds.length - 300)
          : notifiedAdIds,
    };
  }
}
