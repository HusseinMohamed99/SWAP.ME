class AdsModel {
  String name;
  String iD;
  String image;
  String desc;
  String categoryName;
  String productName;
  String swapCategoryName;
  String swapProductName;
  String dateTime;

  AdsModel({
    this.iD = '',
    required this.name,
    required this.image,
    required this.desc,
    required this.categoryName,
    required this.productName,
    this.swapCategoryName = '',
    this.swapProductName = '',
    required this.dateTime,
  });

  AdsModel.fromFireStore(Map<String, dynamic> data)
      : this(
          iD: data['iD']?.toString() ?? '',
          name: data['name']?.toString() ?? '',
          image: data['image']?.toString() ?? '',
          desc: data['desc']?.toString() ?? '',
          categoryName: data['categoryName']?.toString() ?? '',
          productName: data['productName']?.toString() ?? '',
          swapCategoryName: data['swapCategoryName']?.toString() ?? '',
          swapProductName: data['swapProductName']?.toString() ?? '',
          dateTime: data['dateTime']?.toString() ?? '',
        );

  Map<String, dynamic> toFireStore() {
    return {
      'name': name,
      'iD': iD,
      'image': image,
      'desc': desc,
      'categoryName': categoryName,
      'productName': productName,
      'swapCategoryName': swapCategoryName,
      'swapProductName': swapProductName,
      'dateTime': dateTime,
    };
  }
}
