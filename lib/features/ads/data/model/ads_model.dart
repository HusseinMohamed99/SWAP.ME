class AdsModel {
  /// Firestore document id of the ad ('' for a not-yet-saved ad).
  /// Favorites key on this, so every read path fills it from the doc id.
  String adId;
  String name;
  String iD;
  String image;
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
    required this.desc,
    required this.categoryName,
    required this.productName,
    this.swapCategoryName = '',
    this.swapProductName = '',
    required this.dateTime,
    this.status = 'available',
  });

  bool get isSwapped => status == 'swapped';
  bool get isAvailable => !isSwapped;

  AdsModel.fromFireStore(Map<String, dynamic> data)
      : this(
          adId: data['adId']?.toString() ?? '',
          iD: data['iD']?.toString() ?? '',
          name: data['name']?.toString() ?? '',
          image: data['image']?.toString() ?? '',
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
      'image': image,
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
