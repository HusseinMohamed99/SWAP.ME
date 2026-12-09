class CategoryMainModel {
  String name;

  /// English label stored by the seed/admin panel; the app reads
  /// [name] for display today.
  String nameEn;
  String cId;
  String image;

  CategoryMainModel({
    required this.cId,
    required this.name,
    this.nameEn = '',
    required this.image,
  });

  CategoryMainModel.fromFireStore(Map<String, dynamic> data)
      : this(
          cId: data['cId']?.toString() ?? '',
          name: data['name']?.toString() ?? '',
          nameEn: data['nameEn']?.toString() ?? '',
          image: data['image']?.toString() ?? '',
        );

  Map<String, dynamic> toFireStore() {
    return {
      'name': name,
      'nameEn': nameEn,
      'cId': cId,
      'image': image,
    };
  }
}
