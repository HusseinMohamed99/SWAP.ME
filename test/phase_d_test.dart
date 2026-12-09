import 'package:flutter_test/flutter_test.dart';
import 'package:swap_me/core/notifications/push_payload.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/ads/data/saved_search_model.dart';
import 'package:swap_me/features/auth/data/model/user_model.dart';
import 'package:swap_me/features/matching/data/smart_matching.dart';
import 'package:swap_me/features/notifications/data/notification_preferences.dart';

AdsModel ad({
  required String id,
  required String owner,
  String name = 'Item',
  String category = 'Electronics',
  String product = 'Phone',
  String swapCategory = '',
  String swapProduct = '',
  String status = 'available',
  String cityId = '',
  String condition = '',
  String cashMode = '',
  String dateTime = '2026-12-09T10:00:00',
}) {
  return AdsModel(
    adId: id,
    iD: owner,
    name: name,
    image: '',
    desc: 'desc',
    categoryName: category,
    productName: product,
    swapCategoryName: swapCategory,
    swapProductName: swapProduct,
    dateTime: dateTime,
    status: status,
    cityId: cityId,
    condition: condition,
    cashDifferenceMode: cashMode,
  );
}

void main() {
  group('SmartMatching', () {
    final mine = ad(
      id: 'mine1',
      owner: 'me',
      product: 'Phone',
      swapCategory: 'Furniture',
      swapProduct: 'Sofa',
      cityId: 'cairo',
      cashMode: 'pure_swap',
    );

    test('exact reciprocal match scores highest with reasons', () {
      final theirs = ad(
        id: 'their1',
        owner: 'other',
        category: 'Furniture',
        product: 'Sofa',
        swapCategory: 'Electronics',
        swapProduct: 'Phone',
        cityId: 'cairo',
        cashMode: 'pure_swap',
      );
      final match = SmartMatching.scorePair(
        mine,
        theirs,
        viewerId: 'me',
        blockedIds: const {},
      );
      expect(match, isNotNull);
      expect(match!.score, 50 + 50 + 10 + 5);
      expect(match.reasons, contains(MatchReason.exactProductBothWays));
      expect(match.reasons, contains(MatchReason.sameCity));
      expect(match.reasons, contains(MatchReason.pureSwapBoth));
      expect(match.notificationId, 'match_mine1_their1');
    });

    test('category-level reciprocal match still matches, lower', () {
      final theirs = ad(
        id: 'their2',
        owner: 'other',
        category: 'Furniture',
        product: 'Table',
        swapCategory: 'Electronics',
        swapProduct: 'Laptop',
      );
      final match = SmartMatching.scorePair(
        mine,
        theirs,
        viewerId: 'me',
        blockedIds: const {},
      );
      expect(match!.score, 30 + 30);
      expect(match.reasons, contains(MatchReason.categoryBothWays));
    });

    test('one-directional interest is not a match', () {
      final theirs = ad(
        id: 'their3',
        owner: 'other',
        category: 'Furniture',
        product: 'Sofa',
        swapCategory: 'Cars',
        swapProduct: 'Sedan',
      );
      expect(
        SmartMatching.scorePair(mine, theirs,
            viewerId: 'me', blockedIds: const {}),
        isNull,
      );
    });

    test('hidden, swapped, own and blocked ads never match', () {
      AdsModel variant({String status = 'available', String owner = 'other'}) {
        return ad(
          id: 'x$status$owner',
          owner: owner,
          category: 'Furniture',
          product: 'Sofa',
          swapProduct: 'Phone',
          status: status,
        );
      }

      for (final candidate in [
        variant(status: 'hidden'),
        variant(status: 'swapped'),
        variant(owner: 'me'),
      ]) {
        expect(
          SmartMatching.scorePair(mine, candidate,
              viewerId: 'me', blockedIds: const {}),
          isNull,
        );
      }
      expect(
        SmartMatching.scorePair(mine, variant(),
            viewerId: 'me', blockedIds: const {'other'}),
        isNull,
      );
      expect(
        SmartMatching.scorePair(mine, variant(),
            viewerId: null, blockedIds: const {}),
        isNull,
      );
    });

    test('findMatches sorts by strength and dedupes per their ad', () {
      final mySecond = ad(
        id: 'mine2',
        owner: 'me',
        category: 'Books',
        product: 'Novel',
        swapCategory: 'Furniture',
      );
      final strong = ad(
        id: 'strong',
        owner: 'a',
        category: 'Furniture',
        product: 'Sofa',
        swapProduct: 'Phone',
      );
      final weak = ad(
        id: 'weak',
        owner: 'b',
        category: 'Furniture',
        product: 'Chair',
        swapCategory: 'Books',
      );
      final matches = SmartMatching.findMatches(
        myAds: [mine, mySecond],
        allAds: [weak, strong, mine],
        viewerId: 'me',
        blockedIds: const {},
      );
      expect(matches.map((m) => m.theirAd.adId), ['strong', 'weak']);
      expect(matches.first.myAd.adId, 'mine1');
    });

    test('newMatches skips pairs that already alerted', () {
      final theirs = ad(
        id: 'their1',
        owner: 'other',
        category: 'Furniture',
        product: 'Sofa',
        swapProduct: 'Phone',
      );
      final matches = SmartMatching.findMatches(
        myAds: [mine],
        allAds: [theirs],
        viewerId: 'me',
        blockedIds: const {},
      );
      expect(SmartMatching.newMatches(matches, const {}), hasLength(1));
      expect(
        SmartMatching.newMatches(matches, const {'match_mine1_their1'}),
        isEmpty,
      );
    });
  });

  group('SavedSearchModel', () {
    const search = SavedSearchModel(
      id: 's1',
      query: 'sofa',
      cityId: 'cairo',
      condition: 'used_good',
      createdAt: '2026-12-09T09:00:00',
    );

    test('matches only new, available, visible, not-mine ads', () {
      final hit = ad(
        id: 'hit',
        owner: 'other',
        name: 'Leather sofa',
        cityId: 'cairo',
        condition: 'used_good',
      );
      expect(
          search.matchesAd(hit, viewerId: 'me', blockedIds: const {}), isTrue);
      expect(
        search.matchesAd(
          ad(
              id: 'mine',
              owner: 'me',
              name: 'sofa',
              cityId: 'cairo',
              condition: 'used_good'),
          viewerId: 'me',
          blockedIds: const {},
        ),
        isFalse,
      );
      expect(
        search.matchesAd(hit, viewerId: 'me', blockedIds: const {'other'}),
        isFalse,
      );
      expect(
        search.matchesAd(
          ad(
              id: 'hidden',
              owner: 'other',
              name: 'sofa',
              cityId: 'cairo',
              condition: 'used_good',
              status: 'hidden'),
          viewerId: 'me',
          blockedIds: const {},
        ),
        isFalse,
      );
      // Wrong city / condition never matches.
      expect(
        search.matchesAd(
          ad(
              id: 'giza',
              owner: 'other',
              name: 'sofa',
              cityId: 'giza',
              condition: 'used_good'),
          viewerId: 'me',
          blockedIds: const {},
        ),
        isFalse,
      );
    });

    test('notified ledger prevents repeat alerts', () {
      final hit = ad(
        id: 'hit',
        owner: 'other',
        name: 'sofa',
        cityId: 'cairo',
        condition: 'used_good',
      );
      final after = search.copyWith(notifiedAdIds: const ['hit']);
      expect(after.newMatchingAds([hit], viewerId: 'me', blockedIds: const {}),
          isEmpty);
    });

    test('seed ids cover ads that already matched at save time', () {
      final existing = ad(
        id: 'old',
        owner: 'other',
        name: 'sofa',
        cityId: 'cairo',
        condition: 'used_good',
      );
      expect(
        SavedSearchModel.seedNotifiedIds(search, [existing],
            viewerId: 'me', blockedIds: const {}),
        ['old'],
      );
    });

    test('empty criteria never matches and duplicates are detected', () {
      const empty = SavedSearchModel(id: 'e');
      expect(empty.hasCriteria, isFalse);
      expect(
        empty.matchesAd(ad(id: 'a', owner: 'other'),
            viewerId: 'me', blockedIds: const {}),
        isFalse,
      );
      const same = SavedSearchModel(
        id: 's2',
        query: ' Sofa ',
        cityId: 'cairo',
        condition: 'used_good',
      );
      expect(search.sameCriteriaAs(same), isTrue);
    });

    test('firestore round-trip caps the ledger', () {
      final big = SavedSearchModel(
        id: 's3',
        query: 'x',
        notifiedAdIds: [for (var i = 0; i < 350; i++) 'ad$i'],
      );
      final data = big.toFireStore();
      expect((data['notifiedAdIds'] as List).length, 300);
      final back = SavedSearchModel.fromFireStore('s3', data);
      expect(back.query, 'x');
      expect(back.notifiedAdIds.last, 'ad349');
    });
  });

  group('NotificationPreferences', () {
    test('defaults are all on, missing fields stay on', () {
      const prefs = NotificationPreferences();
      expect(prefs.requests && prefs.messages && prefs.matches, isTrue);
      final partial =
          NotificationPreferences.fromFireStore(const {'matches': false});
      expect(partial.matches, isFalse);
      expect(partial.requests, isTrue);
      expect(NotificationPreferences.fromFireStore(null).matches, isTrue);
    });

    test('type mapping respects each switch', () {
      const prefs = NotificationPreferences(
        requests: false,
        messages: true,
        matches: false,
      );
      expect(prefs.allowsType('swap_request'), isFalse);
      expect(prefs.allowsType('swap_request_accepted'), isFalse);
      expect(prefs.allowsType('chat_message'), isTrue);
      expect(prefs.allowsType('smart_match'), isFalse);
      expect(prefs.allowsType('saved_search'), isFalse);
      // Unknown/system types are never silently swallowed.
      expect(prefs.allowsType('system'), isTrue);
      expect(prefs.allowsType('swap_rated'), isTrue);
    });

    test('withCategory toggles one switch only', () {
      const prefs = NotificationPreferences();
      final next = prefs.withCategory(NotificationCategory.messages, false);
      expect(next.messages, isFalse);
      expect(next.requests, isTrue);
      expect(next.toFireStore(),
          {'requests': true, 'messages': false, 'matches': true});
    });
  });

  group('PushPayload', () {
    test('destination routing by type', () {
      expect(const PushPayload(type: 'chat_message').destination,
          PushDestination.chat);
      expect(const PushPayload(type: 'swap_request').destination,
          PushDestination.swapRequests);
      expect(const PushPayload(type: 'swap_request_accepted').destination,
          PushDestination.swapRequests);
      expect(const PushPayload(type: 'smart_match').destination,
          PushDestination.matches);
      expect(const PushPayload(type: 'saved_search').destination,
          PushDestination.savedSearches);
      expect(const PushPayload(type: 'whatever').destination,
          PushDestination.notifications);
    });

    test('local payload JSON round-trips and junk is rejected', () {
      const payload = PushPayload(
        type: 'chat_message',
        adId: 'a1',
        swapRequestId: 'r1',
        chatId: 'r1',
        title: 'رسالة جديدة',
        body: 'hi',
      );
      final back = PushPayload.tryDecode(payload.encode());
      expect(back!.type, 'chat_message');
      expect(back.chatId, 'r1');
      expect(back.title, 'رسالة جديدة');
      expect(PushPayload.tryDecode(null), isNull);
      expect(PushPayload.tryDecode('not json'), isNull);
      expect(PushPayload.tryDecode('[1]'), isNull);
    });
  });

  group('UserModel phase D fields', () {
    test('tokens and preferences parse, defaults when absent', () {
      final user = UserModel.fromFireStore(const {
        'email': 'a@b.c',
        'firstName': 'A',
        'lastName': 'B',
        'uId': 'me',
        'image': '',
        'phone': '',
        'isEmailVerified': true,
        'fcmTokens': ['tok1', 'tok2'],
        'notificationPreferences': {'requests': false},
      });
      expect(user.fcmTokens, ['tok1', 'tok2']);
      expect(user.notificationPreferences.requests, isFalse);
      expect(user.notificationPreferences.matches, isTrue);

      final legacy = UserModel.fromFireStore(const {
        'email': 'a@b.c',
        'firstName': 'A',
        'lastName': 'B',
        'uId': 'me',
        'image': '',
        'phone': '',
        'isEmailVerified': false,
      });
      expect(legacy.fcmTokens, isEmpty);
      expect(legacy.notificationPreferences.matches, isTrue);
      // Sign-up shape never wipes tokens it does not know about.
      expect(legacy.toFireStore().containsKey('fcmTokens'), isFalse);
    });
  });
}
