import 'package:flutter_test/flutter_test.dart';
import 'package:swap_me/features/ads/data/ad_lifecycle.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/matching/data/smart_matching.dart';
import 'package:swap_me/features/moderation/data/model/moderation_models.dart';

AdsModel ad({
  String id = 'ad1',
  String owner = 'owner1',
  String dateTime = '2026-11-01T10:00:00.000',
  String expiresAt = '',
  String productName = 'phone',
  String swapProductName = 'laptop',
}) {
  return AdsModel(
    adId: id,
    iD: owner,
    name: 'item $id',
    image: '',
    desc: '',
    categoryName: 'electronics',
    productName: productName,
    swapCategoryName: 'electronics',
    swapProductName: swapProductName,
    dateTime: dateTime,
    expiresAt: expiresAt,
  );
}

void main() {
  final now = DateTime(2026, 12, 10, 12);

  group('AdExpiry', () {
    test('expiry is publication + 30 days', () {
      expect(
        AdExpiry.expiryFrom(DateTime(2026, 12, 10)),
        DateTime(2027, 1, 9),
      );
    });

    test('stored expiresAt decides, boundary counts as expired', () {
      final alive = ad(expiresAt: '2026-12-10T12:00:01.000');
      final boundary = ad(expiresAt: '2026-12-10T12:00:00.000');
      final dead = ad(expiresAt: '2026-12-01T00:00:00.000');
      expect(AdExpiry.isExpired(alive, now), isFalse);
      expect(AdExpiry.isExpired(boundary, now), isTrue);
      expect(AdExpiry.isExpired(dead, now), isTrue);
    });

    test('legacy ad without expiresAt ages from dateTime + 30', () {
      // Published 2026-11-01, so it expired 2026-12-01.
      expect(AdExpiry.isExpired(ad(), now), isTrue);
      final recent = ad(dateTime: '2026-12-05T10:00:00.000');
      expect(AdExpiry.isExpired(recent, now), isFalse);
    });

    test('unparseable dates never hide an ad', () {
      final broken = ad(dateTime: 'not-a-date', expiresAt: 'junk');
      expect(AdExpiry.effectiveExpiry(broken), isNull);
      expect(AdExpiry.isExpired(broken, now), isFalse);
    });

    test('renewal extends 30 days from the renewal moment', () {
      final renewed = AdExpiry.renewedExpiresAt(now);
      expect(DateTime.parse(renewed), DateTime(2027, 1, 9, 12));
      final revived = ad(expiresAt: renewed);
      expect(AdExpiry.isExpired(revived, now), isFalse);
    });

    test('expiresAt round-trips through the Firestore shape', () {
      final original = ad(expiresAt: '2027-01-09T12:00:00.000');
      final restored = AdsModel.fromFireStore(original.toFireStore());
      expect(restored.expiresAt, original.expiresAt);
      // Legacy shape without the field reads back empty.
      final legacy = AdsModel.fromFireStore(
        ad().toFireStore()..remove('expiresAt'),
      );
      expect(legacy.expiresAt, '');
    });
  });

  group('expired visibility and matching', () {
    final expired = ad(id: 'old', owner: 'other');
    final alive = ad(
      id: 'fresh',
      owner: 'other',
      dateTime: '2026-12-09T10:00:00.000',
    );

    test('expired is hidden from others, visible to owner/admin', () {
      bool visible(AdsModel a, String? viewer, {bool admin = false}) =>
          AdVisibility.isVisibleTo(
            a,
            viewerId: viewer,
            blockedIds: const {},
            viewerIsAdmin: admin,
            now: now,
          );
      expect(visible(expired, 'me'), isFalse);
      expect(visible(expired, 'other'), isTrue);
      expect(visible(expired, 'me', admin: true), isTrue);
      expect(visible(alive, 'me'), isTrue);
      expect(
        AdVisibility.visibleAds(
          [expired, alive],
          viewerId: 'me',
          blockedIds: const {},
          viewerIsAdmin: false,
          now: now,
        ).map((a) => a.adId),
        ['fresh'],
      );
    });

    test('expired ads never match, on either side', () {
      final yesterday =
          DateTime.now().subtract(const Duration(days: 1)).toIso8601String();
      final mine = ad(
        id: 'mine',
        owner: 'me',
        dateTime: yesterday,
        productName: 'laptop',
        swapProductName: 'phone',
      );
      final theirsAlive = ad(
        id: 'theirs',
        owner: 'other',
        dateTime: yesterday,
      );
      // Sanity: the alive pair really is a reciprocal match.
      expect(
        SmartMatching.scorePair(mine, theirsAlive,
            viewerId: 'me', blockedIds: const {}),
        isNotNull,
      );
      final theirsExpired = ad(id: 'theirs', owner: 'other');
      expect(
        SmartMatching.scorePair(mine, theirsExpired,
            viewerId: 'me', blockedIds: const {}),
        isNull,
      );
      final mineExpired = ad(
        id: 'mine',
        owner: 'me',
        productName: 'laptop',
        swapProductName: 'phone',
      );
      expect(
        SmartMatching.scorePair(mineExpired, theirsAlive,
            viewerId: 'me', blockedIds: const {}),
        isNull,
      );
    });
  });

  group('AdDraft', () {
    test('round-trips every field', () {
      const draft = AdDraft(
        name: 'هاتف',
        desc: 'حالة ممتازة',
        productName: 'phone',
        categoryName: 'electronics',
        swapProductName: 'laptop',
        swapCategoryName: 'electronics',
        cityId: 'cairo',
        area: 'مدينة نصر',
        condition: 'used_good',
        cashDifferenceMode: 'cash_allowed',
        cashAmountText: '500',
        coordinatesText: '30.0, 31.2',
      );
      final restored = AdDraft.tryDecode(draft.encode());
      expect(restored, isNotNull);
      expect(restored!.toJson(), draft.toJson());
    });

    test('empty, blank and corrupt drafts decode to null', () {
      expect(const AdDraft().isEmpty, isTrue);
      expect(AdDraft.tryDecode(const AdDraft().encode()), isNull);
      expect(AdDraft.tryDecode(null), isNull);
      expect(AdDraft.tryDecode(''), isNull);
      expect(AdDraft.tryDecode('not json'), isNull);
      expect(AdDraft.tryDecode('[1,2]'), isNull);
    });

    test('partial draft with only a name is kept', () {
      final restored = AdDraft.tryDecode(
        const AdDraft(name: 'كنبة').encode(),
      );
      expect(restored?.name, 'كنبة');
      expect(restored?.desc, '');
    });
  });
}
