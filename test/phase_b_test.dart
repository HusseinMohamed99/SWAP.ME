import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/features/ads/data/ad_options.dart';
import 'package:swap_me/features/ads/data/ads_filter.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';

AdsModel ad({
  String adId = 'ad1',
  String name = 'كرسي',
  String cityId = '',
  String area = '',
  String condition = '',
  String cashDifferenceMode = '',
  double? cashDifferenceAmount,
}) {
  return AdsModel(
    adId: adId,
    iD: 'owner1',
    name: name,
    image: 'https://example.com/a.jpg',
    desc: 'وصف',
    categoryName: 'أثاث',
    productName: 'كراسي',
    dateTime: '2026-12-09T10:00:00.000',
    cityId: cityId,
    area: area,
    condition: condition,
    cashDifferenceMode: cashDifferenceMode,
    cashDifferenceAmount: cashDifferenceAmount,
  );
}

void main() {
  group('Phase B cities', () {
    test('the 30 Egyptian cities exist with bilingual labels', () {
      expect(AdOptions.cities.length, 30);
      expect(AdOptions.cities.first.id, 'cairo');
      expect(AdOptions.cities.last.id, 'other');
      for (final city in AdOptions.cities) {
        expect(city.nameAr, isNotEmpty, reason: city.id);
        expect(city.nameEn, isNotEmpty, reason: city.id);
        expect(AdOptions.isValidCityId(city.id), isTrue);
      }
      expect(AdOptions.cityLabel('alexandria', 'ar'), 'الإسكندرية');
      expect(AdOptions.cityLabel('alexandria', 'en'), 'Alexandria');
      expect(AdOptions.cityLabel('beheira_damanhour', 'ar'), 'البحيرة/دمنهور');
      // Legacy/unknown stays unspecified, never invented.
      expect(AdOptions.cityLabel('', 'ar'), '');
      expect(AdOptions.isValidCityId(''), isFalse);
      expect(AdOptions.isValidCityId('paris'), isFalse);
    });

    test('condition and cash modes are the agreed options', () {
      expect(AdOptions.conditions, [
        'new',
        'used_excellent',
        'used_good',
        'used_fair',
      ]);
      expect(AdOptions.cashDifferenceModes, ['pure_swap', 'cash_allowed']);
    });
  });

  group('Phase B ad model', () {
    test('metadata and counters round-trip through Firestore shape', () {
      final model = ad(
        cityId: 'mansoura',
        area: 'حي الجامعة',
        condition: 'used_excellent',
        cashDifferenceMode: 'cash_allowed',
        cashDifferenceAmount: 500,
      )
        ..latitude = 31.04
        ..longitude = 31.38
        ..viewsCount = 12
        ..favoritesCount = 3;
      final restored = AdsModel.fromFireStore(model.toFireStore());
      expect(restored.cityId, 'mansoura');
      expect(restored.area, 'حي الجامعة');
      expect(restored.latitude, 31.04);
      expect(restored.longitude, 31.38);
      expect(restored.condition, 'used_excellent');
      expect(restored.cashDifferenceMode, 'cash_allowed');
      expect(restored.cashDifferenceAmount, 500);
      expect(restored.viewsCount, 12);
      expect(restored.favoritesCount, 3);
    });

    test('legacy ads read back unspecified with zero counters', () {
      final restored = AdsModel.fromFireStore({
        'name': 'قديم',
        'image': '',
        'desc': '',
        'categoryName': '',
        'productName': '',
        'dateTime': '',
      });
      expect(restored.cityId, '');
      expect(restored.area, '');
      expect(restored.condition, '');
      expect(restored.cashDifferenceMode, '');
      expect(restored.cashDifferenceAmount, isNull);
      expect(restored.viewsCount, 0);
      expect(restored.favoritesCount, 0);
      expect(restored.hasCoordinates, isFalse);
    });

    test('pure swap never stores a cash amount', () {
      final model = ad(
        cashDifferenceMode: 'pure_swap',
        cashDifferenceAmount: 900,
      );
      expect(model.toFireStore().containsKey('cashDifferenceAmount'), isFalse);
    });
  });

  group('Phase B filtering', () {
    final ads = [
      ad(
        adId: 'a',
        cityId: 'cairo',
        area: 'مدينة نصر',
        condition: 'new',
        cashDifferenceMode: 'pure_swap',
      ),
      ad(
        adId: 'b',
        cityId: 'giza',
        condition: 'used_good',
        cashDifferenceMode: 'cash_allowed',
        cashDifferenceAmount: 300,
      ),
      ad(adId: 'legacy'),
    ];

    test('city/condition/cash filters match exactly', () {
      expect(AdsFilter.filter(ads, cityId: 'cairo').map((e) => e.adId), ['a']);
      expect(AdsFilter.filter(ads, condition: 'used_good').map((e) => e.adId), [
        'b',
      ]);
      expect(
        AdsFilter.filter(
          ads,
          cashDifferenceMode: 'cash_allowed',
        ).map((e) => e.adId),
        ['b'],
      );
      // A legacy unspecified ad never matches a specific filter.
      expect(AdsFilter.filter(ads, cityId: 'other'), isEmpty);
      expect(AdsFilter.filter(ads).length, 3);
    });

    test('search matches area and city names in both languages', () {
      expect(AdsFilter.filter(ads, query: 'مدينة نصر').map((e) => e.adId), [
        'a',
      ]);
      expect(AdsFilter.filter(ads, query: 'giza').map((e) => e.adId), ['b']);
      expect(AdsFilter.filter(ads, query: 'الجيزة').map((e) => e.adId), ['b']);
    });

    test('filter chips only offer values that exist', () {
      expect(AdsFilter.citiesOf(ads), ['cairo', 'giza']);
      expect(AdsFilter.conditionsOf(ads), ['new', 'used_good']);
    });
  });

  group('Phase B distance', () {
    test('approximate distance needs coordinates on both sides', () {
      // Cairo -> Alexandria is roughly 180 km straight-line.
      final distance = AdOptions.approximateDistanceKm(
        30.0444,
        31.2357,
        31.2001,
        29.9187,
      );
      expect(distance, isNotNull);
      expect(distance!, inInclusiveRange(170, 195));
      expect(
        AdOptions.approximateDistanceKm(30.0444, 31.2357, null, null),
        isNull,
      );
      expect(
        AdOptions.approximateDistanceKm(null, null, 31.2001, 29.9187),
        isNull,
      );
      expect(
        AdOptions.approximateDistanceKm(999, 31.2357, 31.2001, 29.9187),
        isNull,
      );
    });
  });

  group('Phase B rules, icons and localization', () {
    test('rules narrow counters and validate metadata', () {
      final rules = File('firestore.rules').readAsStringSync();
      for (final city in AdOptions.cities) {
        expect(rules, contains("'${city.id}'"), reason: city.id);
      }
      expect(rules, contains("hasOnly(['viewsCount'])"));
      expect(rules, contains("hasOnly(['favoritesCount'])"));
      expect(rules, contains('views + 1'));
      expect(rules, contains('favorites - 1'));
      expect(rules, contains('countersUnchanged()'));
      expect(rules, contains('validAdMetadata'));
      expect(rules, contains("get('viewsCount', 0) == 0"));
    });

    test('new custom icons exist as assets', () {
      for (final icon in [
        AppAssets.iconCash,
        AppAssets.iconStats,
        AppAssets.iconCondition,
      ]) {
        expect(File(icon).existsSync(), isTrue, reason: icon);
        expect(AppAssets.allIcons, contains(icon));
      }
    });

    test('ar/en keys match and fake labels are gone from views', () {
      final ar = jsonDecode(
        File('lib/core/localization/app_ar.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      final en = jsonDecode(
        File('lib/core/localization/app_en.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      final arKeys = ar.keys.where((k) => !k.startsWith('@')).toSet();
      final enKeys = en.keys.where((k) => !k.startsWith('@')).toSet();
      expect(arKeys, enKeys);
      expect(arKeys, contains('cityUnspecified'));
      expect(arKeys, isNot(contains('cairoEgypt')));
      for (final view in [
        'lib/features/ads/presentation/views/ad_details_view.dart',
        'lib/features/ads/presentation/views/ads_view.dart',
        'lib/features/ads/presentation/views/my_ads_view.dart',
      ]) {
        final source = File(view).readAsStringSync();
        expect(source, isNot(contains('cairoEgypt')), reason: view);
        expect(source, isNot(contains('anHourAgo')), reason: view);
      }
    });
  });
}
