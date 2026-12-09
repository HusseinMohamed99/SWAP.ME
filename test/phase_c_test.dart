import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/catalog/data/model/category_model.dart';
import 'package:swap_me/features/catalog/data/model/product_model.dart';
import 'package:swap_me/features/moderation/data/model/moderation_models.dart';

AdsModel ad({
  String adId = 'ad1',
  String owner = 'owner1',
  String status = 'available',
  String dateTime = '2026-12-09T10:00:00.000',
}) {
  return AdsModel(
    adId: adId,
    iD: owner,
    name: 'كرسي',
    image: 'https://example.com/a.jpg',
    desc: 'وصف',
    categoryName: 'أثاث',
    productName: 'كراسي',
    dateTime: dateTime,
    status: status,
  );
}

void main() {
  group('Phase C reports', () {
    test('document id is deterministic per reporter and target', () {
      expect(
        ReportModel.documentId(
          reporterId: 'me',
          targetType: ReportTargetType.ad,
          targetId: 'ad9',
        ),
        'me_ad_ad9',
      );
      expect(
        ReportModel.documentId(
          reporterId: 'me',
          targetType: ReportTargetType.user,
          targetId: 'u9',
        ),
        'me_user_u9',
      );
    });

    test('reasons are the agreed list', () {
      expect(ReportReasons.all, [
        'spam',
        'fraud',
        'inappropriate',
        'wrong_info',
        'harassment',
        'other',
      ]);
      expect(ReportReasons.isValid('fraud'), isTrue);
      expect(ReportReasons.isValid('rude'), isFalse);
    });

    test('report round-trips and starts open', () {
      final report = ReportModel(
        id: 'me_ad_ad9',
        reporterId: 'me',
        targetType: ReportTargetType.ad,
        targetId: 'ad9',
        targetOwnerId: 'owner1',
        targetTitle: 'كرسي',
        reason: ReportReasons.spam,
        details: '  مكرر  ',
        createdAt: '2026-12-09T12:00:00.000',
      );
      final stored = report.toFireStore();
      expect(stored['status'], 'open');
      expect(stored['details'], 'مكرر');
      final restored = ReportModel.fromFireStore('me_ad_ad9', stored);
      expect(restored.isAdReport, isTrue);
      expect(restored.isOpen, isTrue);
      expect(restored.targetOwnerId, 'owner1');
      final reviewed = restored.copyWith(status: ReportStatus.reviewed);
      expect(reviewed.isOpen, isFalse);
    });
  });

  group('Phase C blocking', () {
    test('blocked user round-trips under their uid', () {
      const blocked = BlockedUserModel(
        uid: 'u7',
        name: 'سامي',
        blockedAt: '2026-12-09T12:00:00.000',
      );
      final restored =
          BlockedUserModel.fromFireStore('u7', blocked.toFireStore());
      expect(restored.uid, 'u7');
      expect(restored.name, 'سامي');
      expect(restored.image, '');
    });
  });

  group('Phase C spam limits', () {
    final now = DateTime(2026, 12, 9, 15);

    test('under both caps publishing is allowed', () {
      final mine = [
        for (var i = 0; i < 4; i++)
          ad(adId: 'a$i', dateTime: '2026-12-09T0$i:00:00.000'),
      ];
      expect(SpamLimits.evaluate(mine, now), SpamLimitResult.ok);
    });

    test('20 active ads hit the active cap; swapped ads do not count', () {
      final active = [
        for (var i = 0; i < 20; i++)
          ad(adId: 'a$i', dateTime: '2026-11-01T10:00:00.000'),
      ];
      expect(
        SpamLimits.evaluate(active, now),
        SpamLimitResult.activeLimitReached,
      );
      final withSwapped = [
        ...active.take(19),
        ad(adId: 'done', status: 'swapped', dateTime: '2026-11-01T10:00:00'),
      ];
      expect(SpamLimits.activeCount(withSwapped), 19);
      expect(SpamLimits.evaluate(withSwapped, now), SpamLimitResult.ok);
    });

    test('hidden ads still count as active', () {
      final mine = [
        for (var i = 0; i < 20; i++)
          ad(
            adId: 'a$i',
            status: 'hidden',
            dateTime: '2026-11-01T10:00:00.000',
          ),
      ];
      expect(
        SpamLimits.evaluate(mine, now),
        SpamLimitResult.activeLimitReached,
      );
    });

    test('5 ads today hit the daily cap; yesterday does not', () {
      final today = [
        for (var i = 0; i < 5; i++)
          ad(adId: 'a$i', dateTime: '2026-12-09T0$i:30:00.000'),
      ];
      expect(
        SpamLimits.evaluate(today, now),
        SpamLimitResult.dailyLimitReached,
      );
      final yesterday = [
        for (var i = 0; i < 5; i++)
          ad(adId: 'a$i', dateTime: '2026-12-08T0$i:30:00.000'),
      ];
      expect(SpamLimits.publishedOn(yesterday, now), 0);
      expect(SpamLimits.evaluate(yesterday, now), SpamLimitResult.ok);
    });

    test('unparseable legacy dates never count toward the daily cap', () {
      final legacy = [ad(dateTime: 'not-a-date'), ad(dateTime: '')];
      expect(SpamLimits.publishedOn(legacy, now), 0);
    });
  });

  group('Phase C admin access', () {
    test('only the exact admin email matches', () {
      expect(AdminAccess.isAdminEmail(AdminAccess.adminEmail), isTrue);
      expect(
        AdminAccess.isAdminEmail('  Hussein.Mohamed.Software@Gmail.com '),
        isTrue,
      );
      expect(AdminAccess.isAdminEmail('hussein.mohamed.software@gmail.co'),
          isFalse);
      expect(AdminAccess.isAdminEmail('someone@example.com'), isFalse);
      expect(AdminAccess.isAdminEmail(''), isFalse);
      expect(AdminAccess.isAdminEmail(null), isFalse);
    });
  });

  group('Phase C ad visibility', () {
    final mine = ad(adId: 'mine', owner: 'me', status: 'hidden');
    final hidden = ad(adId: 'hidden', owner: 'other', status: 'hidden');
    final blockedOwners = ad(adId: 'blocked', owner: 'bad');
    final normal = ad(adId: 'normal', owner: 'other');
    final all = [mine, hidden, blockedOwners, normal];

    test('hidden and blocked-owner ads vanish for a normal viewer', () {
      final visible = AdVisibility.visibleAds(
        all,
        viewerId: 'me',
        blockedIds: {'bad'},
        viewerIsAdmin: false,
      );
      expect(visible.map((a) => a.adId), ['mine', 'normal']);
    });

    test('my own hidden ad stays visible to me', () {
      expect(
        AdVisibility.isVisibleTo(
          mine,
          viewerId: 'me',
          blockedIds: const {},
          viewerIsAdmin: false,
        ),
        isTrue,
      );
    });

    test('the admin sees hidden and blocked ads for moderation', () {
      final visible = AdVisibility.visibleAds(
        all,
        viewerId: 'admin',
        blockedIds: {'bad'},
        viewerIsAdmin: true,
      );
      expect(visible.length, 4);
    });

    test('hidden status reads back and is not available', () {
      final restored = AdsModel.fromFireStore({
        ...ad(status: 'hidden').toFireStore(),
        'adId': 'ad1',
      });
      expect(restored.isHidden, isTrue);
      expect(restored.isAvailable, isFalse);
      expect(restored.isSwapped, isFalse);
    });
  });

  group('Phase C categories carry nameEn', () {
    test('category and product round-trip nameEn', () {
      final category = CategoryMainModel.fromFireStore({
        'name': 'إلكترونيات',
        'nameEn': 'Electronics',
        'cId': 'electronics',
        'image': '',
      });
      expect(category.nameEn, 'Electronics');
      expect(category.toFireStore()['nameEn'], 'Electronics');
      final product = ProductModel.fromFireStore({
        'name': 'هواتف',
        'pId': 'phones',
        'image': '',
      });
      expect(product.nameEn, '');
    });
  });

  group('Phase C assets, l10n and rules', () {
    test('new custom icons exist and are registered', () {
      for (final path in [
        AppAssets.iconFlag,
        AppAssets.iconBan,
        AppAssets.iconShield,
      ]) {
        expect(AppAssets.allIcons, contains(path));
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    });

    test('ar/en keys match and include phase C', () async {
      final ar = jsonDecode(
        await File('lib/core/localization/app_ar.arb').readAsString(),
      ) as Map<String, dynamic>;
      final en = jsonDecode(
        await File('lib/core/localization/app_en.arb').readAsString(),
      ) as Map<String, dynamic>;
      final arKeys = ar.keys.where((k) => !k.startsWith('@')).toSet();
      final enKeys = en.keys.where((k) => !k.startsWith('@')).toSet();
      expect(arKeys, enKeys);
      for (final key in [
        'reportAd',
        'blockUser',
        'blockedUsers',
        'spamActiveLimit',
        'spamDailyLimit',
        'adminPanel',
        'adminReports',
        'hideAd',
        'addCategory',
      ]) {
        expect(enKeys, contains(key), reason: key);
      }
    });

    test('rules pin admin email, reports, blocking and hiding', () async {
      final rules = await File('firestore.rules').readAsString();
      expect(rules, contains(AdminAccess.adminEmail));
      expect(rules, contains('request.auth.token.email'));
      expect(rules, contains('match /reports/{reportId}'));
      expect(rules, contains('match /blocked/{blockedId}'));
      expect(rules, contains('adminModeratesAd'));
      expect(rules, contains("request.resource.data.status == 'hidden'"));
      // One report per reporter/target, admin-only review.
      expect(rules, contains("allow read: if isAdmin();"));
      // Categories are admin-writable, never public.
      expect(rules, contains('validCategoryFields'));
      expect(rules, isNot(contains('allow write: if signedIn();')));
    });
  });
}
