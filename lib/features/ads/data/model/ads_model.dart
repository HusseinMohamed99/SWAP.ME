class AdsModel {
  /// Firestore document id of the ad ('' for a not-yet-saved ad).
  /// Favorites key on this, so every read path fills it from the doc id.
  String adId;
  String name;
  String iD;

  /// Cover photo URL (first of [images]), kept as its own field so
  /// cards, favorites snapshots and swap requests written before
  /// phase 5 keep working unchanged.
  String image;

  /// All photo URLs in display order (Cloudinary, phase 5). Ads
  /// created before phase 5 have only [image]; [allImages]
  /// normalizes both shapes.
  List<String> images;
  String desc;
  String categoryName;
  String productName;
  String swapCategoryName;
  String swapProductName;
  String dateTime;

  /// 'available', 'swapped', or 'hidden' (phase C: hidden by the
  /// admin after a report; visible only to its owner and the admin,
  /// filtered out of every public list/search). Ads created before
  /// phase 4 have no stored status and read back as available.
  String status;

  /// Phase B location: city id from `AdOptions.cities` ('' on legacy
  /// ads = unspecified), free-text district/area, and optional
  /// hand-entered coordinates (no location package by design).
  String cityId;
  String area;
  double? latitude;
  double? longitude;

  /// Phase B item condition id (`new`, `used_excellent`, `used_good`,
  /// `used_fair`; '' on legacy ads = unspecified).
  String condition;

  /// Phase B cash-difference terms: `pure_swap` or `cash_allowed`
  /// ('' on legacy ads = unspecified), with an optional approximate
  /// amount in EGP when a cash difference is allowed.
  String cashDifferenceMode;
  double? cashDifferenceAmount;

  /// Phase B stats counters maintained on the ad document:
  /// detail-page opens by other users, and how many other users
  /// currently favorite the ad. Legacy ads read back as 0 — counting
  /// honestly starts when phase B ships, nothing is backfilled.
  int viewsCount;
  int favoritesCount;

  /// ISO expiry stamp (publication/renewal + 30 days). '' on
  /// legacy ads, which `AdExpiry` ages from [dateTime] instead.
  String expiresAt;

  AdsModel({
    this.adId = '',
    this.iD = '',
    required this.name,
    required this.image,
    List<String>? images,
    required this.desc,
    required this.categoryName,
    required this.productName,
    this.swapCategoryName = '',
    this.swapProductName = '',
    required this.dateTime,
    this.status = 'available',
    this.cityId = '',
    this.area = '',
    this.latitude,
    this.longitude,
    this.condition = '',
    this.cashDifferenceMode = '',
    this.cashDifferenceAmount,
    this.viewsCount = 0,
    this.favoritesCount = 0,
    this.expiresAt = '',
  }) : images = normalizeImages(images, image);

  /// Non-empty, de-duplicated photo URLs in order. Falls back to the
  /// single legacy [image] when no list was stored.
  static List<String> normalizeImages(List<String>? images, String image) {
    final result = <String>[];
    for (final url in [
      ...?images,
      if (images == null || images.isEmpty) image,
    ]) {
      final trimmed = url.trim();
      if (trimmed.isNotEmpty && !result.contains(trimmed)) {
        result.add(trimmed);
      }
    }
    return result;
  }

  /// Every photo to display; empty only for a photo-less legacy ad.
  List<String> get allImages => normalizeImages(images, image);

  bool get isSwapped => status == 'swapped';
  bool get isHidden => status == 'hidden';
  bool get isAvailable => !isSwapped && !isHidden;

  bool get hasCity => cityId.isNotEmpty;
  bool get hasCoordinates =>
      latitude != null &&
      longitude != null &&
      latitude! >= -90 &&
      latitude! <= 90 &&
      longitude! >= -180 &&
      longitude! <= 180;
  bool get allowsCashDifference => cashDifferenceMode == 'cash_allowed';

  AdsModel.fromFireStore(Map<String, dynamic> data)
      : this(
          adId: data['adId']?.toString() ?? '',
          iD: data['iD']?.toString() ?? '',
          name: data['name']?.toString() ?? '',
          image: data['image']?.toString() ?? '',
          images: (data['images'] as List<dynamic>?)
              ?.map((url) => url.toString())
              .toList(),
          desc: data['desc']?.toString() ?? '',
          categoryName: data['categoryName']?.toString() ?? '',
          productName: data['productName']?.toString() ?? '',
          swapCategoryName: data['swapCategoryName']?.toString() ?? '',
          swapProductName: data['swapProductName']?.toString() ?? '',
          dateTime: data['dateTime']?.toString() ?? '',
          status: data['status']?.toString() ?? 'available',
          cityId: data['cityId']?.toString() ?? '',
          area: data['area']?.toString() ?? '',
          latitude: (data['latitude'] as num?)?.toDouble(),
          longitude: (data['longitude'] as num?)?.toDouble(),
          condition: data['condition']?.toString() ?? '',
          cashDifferenceMode: data['cashDifferenceMode']?.toString() ?? '',
          cashDifferenceAmount:
              (data['cashDifferenceAmount'] as num?)?.toDouble(),
          viewsCount: (data['viewsCount'] as num?)?.toInt() ?? 0,
          favoritesCount: (data['favoritesCount'] as num?)?.toInt() ?? 0,
          expiresAt: data['expiresAt']?.toString() ?? '',
        );

  Map<String, dynamic> toFireStore() {
    return {
      'adId': adId,
      'name': name,
      'iD': iD,
      'image': allImages.isEmpty ? image : allImages.first,
      'images': allImages,
      'desc': desc,
      'categoryName': categoryName,
      'productName': productName,
      'swapCategoryName': swapCategoryName,
      'swapProductName': swapProductName,
      'dateTime': dateTime,
      'status': status,
      'cityId': cityId,
      'area': area.trim(),
      if (hasCoordinates) 'latitude': latitude,
      if (hasCoordinates) 'longitude': longitude,
      'condition': condition,
      'cashDifferenceMode': cashDifferenceMode,
      if (allowsCashDifference &&
          cashDifferenceAmount != null &&
          cashDifferenceAmount! > 0)
        'cashDifferenceAmount': cashDifferenceAmount,
      'viewsCount': viewsCount,
      'favoritesCount': favoritesCount,
      if (expiresAt.isNotEmpty) 'expiresAt': expiresAt,
    };
  }

  /// Snapshot stored under `users/{uid}/favorites/{adId}` so the
  /// favorites list renders without re-reading every ad document.
  Map<String, dynamic> toFavoriteFireStore() {
    return {...toFireStore(), 'savedAt': DateTime.now().toIso8601String()};
  }
}
