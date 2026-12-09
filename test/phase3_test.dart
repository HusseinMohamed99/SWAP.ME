import 'package:flutter_test/flutter_test.dart';
import 'package:swap_me/features/ads/data/ads_filter.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/notifications/data/model/notification_model.dart';

AdsModel ad({
  String adId = 'a1',
  String name = 'iPhone 12',
  String desc = 'حالة ممتازة',
  String categoryName = 'إلكترونيات',
  String productName = 'هواتف',
  String swapProductName = 'لابتوب',
}) {
  return AdsModel(
    adId: adId,
    iD: 'owner-1',
    name: name,
    image: '',
    desc: desc,
    categoryName: categoryName,
    productName: productName,
    swapCategoryName: 'إلكترونيات',
    swapProductName: swapProductName,
    dateTime: '2026-12-09T00:00:00.000',
  );
}

void main() {
  group('AdsFilter', () {
    final ads = [
      ad(),
      ad(
        adId: 'a2',
        name: 'كنبة',
        desc: 'كنبة ثلاثية',
        categoryName: 'أثاث ومنزل',
        productName: 'أثاث',
        swapProductName: 'ترابيزة',
      ),
      ad(
        adId: 'a3',
        name: 'Samsung Galaxy',
        desc: 'شاشة كبيرة',
        categoryName: 'إلكترونيات',
        productName: 'هواتف',
        swapProductName: 'تابلت',
      ),
    ];

    test('empty query and no category returns everything', () {
      expect(AdsFilter.filter(ads), hasLength(3));
    });

    test('query matches name case-insensitively', () {
      final result = AdsFilter.filter(ads, query: 'iphone');
      expect(result.map((a) => a.adId), ['a1']);
    });

    test('query matches description and swap target', () {
      expect(AdsFilter.filter(ads, query: 'ثلاثية'), hasLength(1));
      expect(
        AdsFilter.filter(ads, query: 'لابتوب').map((a) => a.adId),
        ['a1'],
      );
    });

    test('category filter narrows, and combines with query', () {
      expect(
        AdsFilter.filter(ads, categoryName: 'إلكترونيات'),
        hasLength(2),
      );
      expect(
        AdsFilter.filter(ads, query: 'galaxy', categoryName: 'أثاث ومنزل'),
        isEmpty,
      );
    });

    test('categoriesOf is distinct and in first-seen order', () {
      expect(AdsFilter.categoriesOf(ads), ['إلكترونيات', 'أثاث ومنزل']);
    });
  });

  group('AdsModel phase 3', () {
    test('adId round-trips through Firestore maps', () {
      final model = AdsModel.fromFireStore(ad().toFireStore());
      expect(model.adId, 'a1');
      expect(model.iD, 'owner-1');
    });

    test('favorite snapshot keeps the ad fields and adds savedAt', () {
      final snapshot = ad().toFavoriteFireStore();
      expect(snapshot['adId'], 'a1');
      expect(snapshot['name'], 'iPhone 12');
      expect(snapshot['savedAt'], isA<String>());
      // And it parses back into an ad for the favorites list.
      expect(AdsModel.fromFireStore(snapshot).adId, 'a1');
    });
  });

  group('NotificationModel', () {
    test('parses Firestore data with safe defaults', () {
      final item = NotificationModel.fromFireStore('n1', {
        'title': 'طلب مقايضة جديد',
        'body': 'عايز يبدّل معاك',
        'type': 'swap_request',
        'adId': 'a1',
        'senderId': 'user-2',
        'isRead': false,
        'createdAt': '2026-12-09T10:00:00.000',
      });
      expect(item.id, 'n1');
      expect(item.isRead, isFalse);
      expect(item.type, 'swap_request');

      final bare = NotificationModel.fromFireStore('n2', {});
      expect(bare.title, '');
      expect(bare.isRead, isFalse);
      expect(bare.type, 'system');
    });

    test('copyWith marks read without touching other fields', () {
      const item = NotificationModel(id: 'n1', title: 't', body: 'b');
      final read = item.copyWith(isRead: true);
      expect(read.isRead, isTrue);
      expect(read.title, 't');
      expect(item.isRead, isFalse);
    });
  });
}
