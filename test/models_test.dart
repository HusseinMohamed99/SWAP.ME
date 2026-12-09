import 'package:flutter_test/flutter_test.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/catalog/data/model/category_model.dart';
import 'package:swap_me/features/catalog/data/model/product_model.dart';
import 'package:swap_me/features/auth/data/model/user_model.dart';

void main() {
  group('AdsModel', () {
    test('round-trips through Firestore map including swap target', () {
      final model = AdsModel(
        iD: 'user-1',
        name: 'Bike',
        image: 'https://example.com/bike.png',
        desc: 'Almost new',
        categoryName: 'Vehicles',
        productName: 'Bicycles',
        swapCategoryName: 'Electronics',
        swapProductName: 'Phones',
        dateTime: '2026-12-09 10:00:00',
      );

      final restored = AdsModel.fromFireStore(model.toFireStore());

      expect(restored.iD, 'user-1');
      expect(restored.name, 'Bike');
      expect(restored.categoryName, 'Vehicles');
      expect(restored.productName, 'Bicycles');
      expect(restored.swapCategoryName, 'Electronics');
      expect(restored.swapProductName, 'Phones');
      expect(restored.dateTime, '2026-12-09 10:00:00');
    });

    test('tolerates missing and null fields from old documents', () {
      final model = AdsModel.fromFireStore(<String, dynamic>{
        'name': 'Old ad',
        'categoryName': null,
      });

      expect(model.name, 'Old ad');
      expect(model.iD, '');
      expect(model.image, '');
      expect(model.categoryName, '');
      expect(model.swapCategoryName, '');
      expect(model.swapProductName, '');
    });
  });

  group('CategoryMainModel and ProductModel', () {
    test('parse Firestore maps and default missing fields', () {
      final category = CategoryMainModel.fromFireStore(<String, dynamic>{
        'cId': 'clothes',
        'name': 'Clothes',
      });
      final product = ProductModel.fromFireStore(<String, dynamic>{
        'pId': 'men',
        'name': 'Men clothes',
        'image': 'https://example.com/men.png',
      });

      expect(category.cId, 'clothes');
      expect(category.image, '');
      expect(product.pId, 'men');
      expect(product.toFireStore()['name'], 'Men clothes');
    });
  });

  group('UserModel', () {
    test('fullName joins first and last name', () {
      final user = UserModel.fromFireStore(<String, dynamic>{
        'uId': 'u1',
        'firstName': 'Hussein',
        'lastName': 'Mohamed',
        'email': 'h@example.com',
        'phone': '0100',
        'isEmailVerified': true,
      });

      expect(user.fullName, 'Hussein Mohamed');
      expect(user.isEmailVerified, isTrue);
      expect(user.image, '');
    });

    test('isEmailVerified defaults to false when absent', () {
      final user = UserModel.fromFireStore(<String, dynamic>{});
      expect(user.isEmailVerified, isFalse);
      expect(user.fullName, '');
    });
  });
}
