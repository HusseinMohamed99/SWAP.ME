import 'package:flutter_test/flutter_test.dart';
import 'package:swap_me/features/ads/data/ads_filter.dart';
import 'package:swap_me/features/ads/data/discovery.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';

AdsModel ad(
  String id, {
  String name = 'item',
  String dateTime = '2026-12-01T10:00:00.000',
  int views = 0,
  int favorites = 0,
}) {
  return AdsModel(
    adId: id,
    iD: 'owner-$id',
    name: name,
    image: '',
    desc: '',
    categoryName: 'cat',
    productName: 'product',
    dateTime: dateTime,
    viewsCount: views,
    favoritesCount: favorites,
  );
}

void main() {
  group('ArabicSearchNormalizer', () {
    test('strips tashkeel and tatweel', () {
      expect(ArabicSearchNormalizer.normalize('هَاتِفٌ'), 'هاتف');
      expect(ArabicSearchNormalizer.normalize('هاااتف'), 'هاااتف');
      expect(ArabicSearchNormalizer.normalize('هــاتف'), 'هاتف');
    });

    test('folds alef variants, teh marbuta and alef maksura', () {
      expect(ArabicSearchNormalizer.normalize('أإآٱ'), 'اااا');
      expect(ArabicSearchNormalizer.normalize('سيارة'), 'سياره');
      expect(ArabicSearchNormalizer.normalize('على'), 'علي');
    });

    test('folds hamza carriers', () {
      expect(ArabicSearchNormalizer.normalize('مؤمن'), 'مومن');
      expect(ArabicSearchNormalizer.normalize('سائل'), 'سايل');
    });

    test('folds Arabic-Indic digits and lowercases Latin', () {
      expect(ArabicSearchNormalizer.normalize('آيفون ١٥'), 'ايفون 15');
      expect(ArabicSearchNormalizer.normalize('iPhone ۱۵'), 'iphone 15');
    });

    test('collapses whitespace', () {
      expect(ArabicSearchNormalizer.normalize('  هاتف   جديد '), 'هاتف جديد');
    });
  });

  group('AdsFilter normalized search', () {
    final ads = [
      ad('1', name: 'آيفون ١٥ برو'),
      ad('2', name: 'سيارةٌ حمراء'),
      ad('3', name: 'كنبة على الطراز الحديث'),
    ];

    test('matches across alef/digit spellings', () {
      expect(AdsFilter.filter(ads, query: 'ايفون 15').map((a) => a.adId), [
        '1',
      ]);
    });

    test('matches teh marbuta written as heh and without tashkeel', () {
      expect(AdsFilter.filter(ads, query: 'سياره حمراء').map((a) => a.adId), [
        '2',
      ]);
    });

    test('matches alef maksura written as yeh', () {
      expect(AdsFilter.filter(ads, query: 'علي الطراز').map((a) => a.adId), [
        '3',
      ]);
    });
  });

  group('AdsSorting', () {
    final ads = [
      ad('old', dateTime: '2026-11-01T10:00:00.000', views: 50, favorites: 1),
      ad('new', dateTime: '2026-12-09T10:00:00.000', views: 5, favorites: 9),
      ad('mid', dateTime: '2026-12-01T10:00:00.000', views: 20, favorites: 9),
    ];

    test('newest and oldest by dateTime', () {
      expect(AdsSorting.sort(ads, AdsSort.newest).map((a) => a.adId), [
        'new',
        'mid',
        'old',
      ]);
      expect(AdsSorting.sort(ads, AdsSort.oldest).map((a) => a.adId), [
        'old',
        'mid',
        'new',
      ]);
    });

    test('most viewed / most favorited, ties keep incoming order', () {
      expect(AdsSorting.sort(ads, AdsSort.mostViewed).map((a) => a.adId), [
        'old',
        'mid',
        'new',
      ]);
      expect(AdsSorting.sort(ads, AdsSort.mostFavorited).map((a) => a.adId), [
        'new',
        'mid',
        'old',
      ]);
    });

    test('unparseable dates sink to the end of newest', () {
      final broken = [ad('bad', dateTime: 'not-a-date'), ad('ok')];
      expect(AdsSorting.sort(broken, AdsSort.newest).map((a) => a.adId), [
        'ok',
        'bad',
      ]);
    });

    test('filter applies the requested sort', () {
      expect(
        AdsFilter.filter(ads, sort: AdsSort.mostViewed).map((a) => a.adId),
        ['old', 'mid', 'new'],
      );
    });
  });

  group('SearchHistoryLogic', () {
    test('newest first, de-duplicated, capped at 10', () {
      var history = <String>[];
      for (var i = 0; i < 12; i++) {
        history = SearchHistoryLogic.add(history, 'بحث $i');
      }
      expect(history, hasLength(10));
      expect(history.first, 'بحث 11');
      history = SearchHistoryLogic.add(history, 'بحث 5');
      expect(history.first, 'بحث 5');
      expect(history.where((e) => e == 'بحث 5'), hasLength(1));
    });

    test('de-duplicates under normalization and ignores empty', () {
      var history = SearchHistoryLogic.add([], 'هاتف');
      history = SearchHistoryLogic.add(history, 'هَاتِف');
      expect(history, ['هَاتِف']);
      expect(SearchHistoryLogic.add(history, '   '), history);
    });
  });

  group('RecentlyViewedLogic', () {
    test('newest first, de-duplicated, capped at 20, ignores empty', () {
      var ids = <String>[];
      for (var i = 0; i < 25; i++) {
        ids = RecentlyViewedLogic.add(ids, 'ad$i');
      }
      expect(ids, hasLength(20));
      expect(ids.first, 'ad24');
      ids = RecentlyViewedLogic.add(ids, 'ad10');
      expect(ids.first, 'ad10');
      expect(ids.where((e) => e == 'ad10'), hasLength(1));
      expect(RecentlyViewedLogic.add(ids, ''), ids);
    });

    test('resolve keeps view order and skips unloaded ids', () {
      final ads = [ad('a'), ad('b'), ad('c')];
      expect(
        RecentlyViewedLogic.resolve([
          'c',
          'missing',
          'a',
        ], ads)
            .map((e) => e.adId),
        ['c', 'a'],
      );
    });
  });
}
