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

  /// 'available' or 'swapped'. Ads created before phase 4 have no
  /// stored status and read back as available.
  String status;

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
  }) : images = normalizeImages(images, image);

  /// Non-empty, de-duplicated photo URLs in order. Falls back to the
  /// single legacy [image] when no list was stored.
  static List<String> normalizeImages(List<String>? images, String image) {
    final result = <String>[];
    for (final url in [
      ...?images,
      if (images == null || images.isEmpty) image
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
  bool get isAvailable => !isSwapped;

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
    };
  }

  /// Snapshot stored under `users/{uid}/favorites/{adId}` so the
  /// favorites list renders without re-reading every ad document.
  Map<String, dynamic> toFavoriteFireStore() {
    return {
      ...toFireStore(),
      'savedAt': DateTime.now().toIso8601String(),
    };
  }
}
