class ProductModel {
  String name;

  /// English label stored by the seed/admin panel; the app reads
  /// [name] for display today.
  String nameEn;
  String pId;
  String image;

  ProductModel({
    required this.pId,
    required this.name,
    this.nameEn = '',
    required this.image,
  });

  ProductModel.fromFireStore(Map<String, dynamic> data)
      : this(
          pId: data['pId']?.toString() ?? '',
          name: data['name']?.toString() ?? '',
          nameEn: data['nameEn']?.toString() ?? '',
          image: data['image']?.toString() ?? '',
        );

  Map<String, dynamic> toFireStore() {
    return {
      'name': name,
      'nameEn': nameEn,
      'pId': pId,
      'image': image,
    };
  }
}
