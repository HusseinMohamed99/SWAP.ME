import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:swap_me/core/deep_link/ad_link.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/matching/data/triple_swap.dart';
import 'package:swap_me/features/swap_requests/data/model/swap_request_model.dart';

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
  String cashMode = '',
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
    dateTime: '2026-12-09T10:00:00',
    status: status,
    cityId: cityId,
    cashDifferenceMode: cashMode,
  );
}

/// A (me, Phone, wants Sofa) -> B (Sofa, wants Bike) -> C (Bike,
/// wants Phone) -> A.
List<AdsModel> trio({
  String bStatus = 'available',
  String cStatus = 'available',
  String cOwner = 'userC',
  String cityId = 'cairo',
  String cashMode = 'pure_swap',
}) {
  return [
    ad(
      id: 'adA',
      owner: 'me',
      name: 'My phone',
      product: 'Phone',
      swapProduct: 'Sofa',
      cityId: cityId,
      cashMode: cashMode,
    ),
    ad(
      id: 'adB',
      owner: 'userB',
      name: 'Sofa',
      category: 'Furniture',
      product: 'Sofa',
      swapProduct: 'Bike',
      status: bStatus,
      cityId: cityId,
      cashMode: cashMode,
    ),
    ad(
      id: 'adC',
      owner: cOwner,
      name: 'Bike',
      category: 'Sports',
      product: 'Bike',
      swapProduct: 'Phone',
      status: cStatus,
      cityId: cityId,
      cashMode: cashMode,
    ),
  ];
}

SwapRequestModel leg(
  String legNumber,
  SwapRequestStatus status, {
  String chainId = 'chain1',
}) {
  return SwapRequestModel(
    id: '${chainId}_$legNumber',
    senderId: 'me',
    receiverId: legNumber == '1' ? 'userB' : 'userC',
    senderAdId: legNumber == '1' ? 'adC' : 'adA',
    receiverAdId: legNumber == '1' ? 'adB' : 'adC',
    status: status,
    createdAt: '2026-12-09T12:00:00',
    chainId: chainId,
    chainLeg: legNumber,
    chainSiblingRequestId: '${chainId}_${legNumber == '1' ? '2' : '1'}',
    chainInitiatorId: 'me',
    chainParticipantIds: const ['me', 'userB', 'userC'],
    chainAdIds: const ['adA', 'adB', 'adC'],
    chainAdNames: const ['My phone', 'Sofa', 'Bike'],
  );
}

void main() {
  group('TripleSwap.findChains', () {
    test('exact A->B->C->A chain scores highest with reasons', () {
      final ads = trio();
      final chains = TripleSwap.findChains(
        myAds: [ads[0]],
        allAds: ads,
        viewerId: 'me',
        blockedIds: const {},
      );
      expect(chains, hasLength(1));
      final chain = chains.single;
      expect(chain.adIds, ['adA', 'adB', 'adC']);
      expect(chain.participantIds, ['me', 'userB', 'userC']);
      expect(chain.legScores, [50, 50, 50]);
      expect(chain.score, 150 + 10 + 5);
      expect(
        chain.reasons,
        contains(TripleChainReason.exactProductAllWays),
      );
      expect(chain.reasons, contains(TripleChainReason.sameCityAll));
      expect(chain.reasons, contains(TripleChainReason.pureSwapAll));
    });

    test('category-level legs still chain, lower', () {
      final mine = ad(
        id: 'adA',
        owner: 'me',
        product: 'Phone',
        swapCategory: 'Furniture',
      );
      final second = ad(
        id: 'adB',
        owner: 'userB',
        category: 'Furniture',
        product: 'Sofa',
        swapCategory: 'Sports',
      );
      final third = ad(
        id: 'adC',
        owner: 'userC',
        category: 'Sports',
        product: 'Bike',
        swapCategory: 'Electronics',
      );
      final chains = TripleSwap.findChains(
        myAds: [mine],
        allAds: [mine, second, third],
        viewerId: 'me',
        blockedIds: const {},
      );
      expect(chains, hasLength(1));
      expect(chains.single.legScores, [30, 30, 30]);
      expect(
        chains.single.reasons,
        contains(TripleChainReason.categoryAllWays),
      );
    });

    test('a broken leg means no chain', () {
      final ads = trio();
      // C wants a Laptop, not my Phone: C->A leg breaks.
      ads[2] = ad(
        id: 'adC',
        owner: 'userC',
        product: 'Bike',
        swapProduct: 'Laptop',
      );
      expect(
        TripleSwap.findChains(
          myAds: [ads[0]],
          allAds: ads,
          viewerId: 'me',
          blockedIds: const {},
        ),
        isEmpty,
      );
    });

    test('hidden, swapped, blocked and same-owner ads never chain', () {
      for (final ads in [
        trio(bStatus: 'hidden'),
        trio(cStatus: 'swapped'),
        trio(cOwner: 'userB'),
      ]) {
        expect(
          TripleSwap.findChains(
            myAds: [ads[0]],
            allAds: ads,
            viewerId: 'me',
            blockedIds: const {},
          ),
          isEmpty,
        );
      }
      final ads = trio();
      expect(
        TripleSwap.findChains(
          myAds: [ads[0]],
          allAds: ads,
          viewerId: 'me',
          blockedIds: const {'userC'},
        ),
        isEmpty,
      );
      expect(
        TripleSwap.findChains(
          myAds: [ads[0]],
          allAds: ads,
          viewerId: null,
          blockedIds: const {},
        ),
        isEmpty,
      );
    });

    test('my own ads are never B or C, strongest trio per B+C kept', () {
      final ads = trio();
      final weakerMine = ad(
        id: 'adA2',
        owner: 'me',
        product: 'Phone',
        swapCategory: 'Furniture',
      );
      final chains = TripleSwap.findChains(
        myAds: [weakerMine, ads[0]],
        allAds: [...ads, weakerMine],
        viewerId: 'me',
        blockedIds: const {},
      );
      expect(chains, hasLength(1));
      expect(chains.single.myAd.adId, 'adA');
    });
  });

  group('TripleSwap chain state', () {
    test('pending, partial, full and cancelled derive from legs', () {
      expect(
        TripleSwap.chainState([
          leg('1', SwapRequestStatus.pending),
          leg('2', SwapRequestStatus.pending),
        ]),
        TripleChainState.pending,
      );
      expect(
        TripleSwap.chainState([
          leg('1', SwapRequestStatus.accepted),
          leg('2', SwapRequestStatus.pending),
        ]),
        TripleChainState.partiallyAccepted,
      );
      expect(
        TripleSwap.chainState([
          leg('1', SwapRequestStatus.accepted),
          leg('2', SwapRequestStatus.accepted),
        ]),
        TripleChainState.fullyAccepted,
      );
      // One rejection cancels the chain even if the other accepted.
      expect(
        TripleSwap.chainState([
          leg('1', SwapRequestStatus.accepted),
          leg('2', SwapRequestStatus.rejected),
        ]),
        TripleChainState.cancelled,
      );
      expect(
        TripleSwap.chainState([
          leg('1', SwapRequestStatus.cancelled),
          leg('2', SwapRequestStatus.pending),
        ]),
        TripleChainState.cancelled,
      );
    });

    test('groupChains groups legs and ignores pairwise requests', () {
      const pairwise = SwapRequestModel(
        id: 'plain1',
        senderId: 'me',
        receiverId: 'userB',
        senderAdId: 'adA',
        receiverAdId: 'adB',
      );
      final groups = TripleSwap.groupChains([
        leg('2', SwapRequestStatus.pending),
        pairwise,
        leg('1', SwapRequestStatus.accepted),
      ]);
      expect(groups, hasLength(1));
      expect(groups.single.chainId, 'chain1');
      expect(groups.single.firstLeg!.chainLeg, '1');
      expect(groups.single.secondLeg!.chainLeg, '2');
      expect(groups.single.state, TripleChainState.partiallyAccepted);
      expect(groups.single.isActive, isTrue);
      expect(groups.single.pendingLegFor('userC')!.id, 'chain1_2');
      expect(groups.single.pendingLegFor('userB'), isNull);
    });

    test('chain fields round-trip through Firestore shape', () {
      final original = leg('1', SwapRequestStatus.pending);
      final restored = SwapRequestModel.fromFireStore(
        original.id,
        original.toFireStore(),
      );
      expect(restored.isChainLeg, isTrue);
      expect(restored.chainSiblingRequestId, 'chain1_2');
      expect(restored.chainParticipantIds, ['me', 'userB', 'userC']);
      expect(restored.chainAdIds, ['adA', 'adB', 'adC']);
      expect(restored.isChainParticipant('userC'), isTrue);
      expect(restored.isChainParticipant('stranger'), isFalse);
      // Chain legs never confirm/rate pairwise.
      expect(
        restored
            .copyWith(status: SwapRequestStatus.accepted)
            .canConfirmBy('userB'),
        isFalse,
      );
      // A legacy pairwise document has empty chain fields.
      final legacy = SwapRequestModel.fromFireStore('old1', {
        'senderId': 'me',
        'receiverId': 'userB',
        'senderAdId': 'adA',
        'receiverAdId': 'adB',
        'status': 'pending',
      });
      expect(legacy.isChainLeg, isFalse);
      expect(legacy.chainParticipantIds, isEmpty);
    });
  });

  group('AdLink sharing and deep links', () {
    final sharedAd = ad(
      id: 'AbC123xYz',
      owner: 'userB',
      name: 'Sofa',
      swapProduct: 'Bike',
    );

    test('landing and app link shapes carry only the ad id', () {
      expect(
        AdLink.landingUrl('AbC123xYz'),
        'https://husseinmohamed99.github.io/Baddilha/?ad=AbC123xYz',
      );
      expect(AdLink.appUrl('AbC123xYz'), 'baddilha://ad/AbC123xYz');
    });

    test('share text is localized and ends with the landing link', () {
      final arabic = AdLink.shareText(sharedAd, isArabic: true);
      expect(arabic, contains('«Sofa»'));
      expect(arabic, contains('Bike'));
      expect(arabic, endsWith(AdLink.landingUrl('AbC123xYz')));
      final english = AdLink.shareText(sharedAd, isArabic: false);
      expect(english, contains('"Sofa"'));
      expect(english, contains('swap it for: Bike'));
      expect(english, endsWith(AdLink.landingUrl('AbC123xYz')));
    });

    test('parseAdId accepts every supported link shape', () {
      expect(AdLink.parseAdId('baddilha://ad/AbC123xYz'), 'AbC123xYz');
      expect(
        AdLink.parseAdId(
          'https://husseinmohamed99.github.io/Baddilha/?ad=AbC123xYz',
        ),
        'AbC123xYz',
      );
      expect(
        AdLink.parseAdId(
          'https://husseinmohamed99.github.io/Baddilha/#ad=AbC123xYz',
        ),
        'AbC123xYz',
      );
      expect(AdLink.parseAdId('/ad/AbC123xYz'), 'AbC123xYz');
      expect(AdLink.parseAdId('ad/AbC123xYz'), 'AbC123xYz');
    });

    test('parseAdId rejects malformed or smuggled ids', () {
      expect(AdLink.parseAdId(null), isNull);
      expect(AdLink.parseAdId(''), isNull);
      expect(AdLink.parseAdId('baddilha://ad/'), isNull);
      expect(AdLink.parseAdId('baddilha://user/AbC123'), isNull);
      expect(
        AdLink.parseAdId('https://example.com/?ad=../../users/me'),
        isNull,
      );
      expect(AdLink.parseAdId('/ad/has%20space'), isNull);
      expect(AdLink.isValidAdId('a' * 129), isFalse);
    });

    test('deep-link inbox is consumed exactly once', () {
      DeepLinkInbox.pendingAdId = 'AbC123xYz';
      expect(DeepLinkInbox.consume(), 'AbC123xYz');
      expect(DeepLinkInbox.consume(), isNull);
    });
  });

  group('Phase E wiring', () {
    test('chain icon asset exists and is registered', () {
      expect(AppAssets.allIcons, contains(AppAssets.iconChain));
      expect(File(AppAssets.iconChain).existsSync(), isTrue);
    });

    test('ar/en ARB key sets stay identical', () {
      Set<String> keys(String path) {
        final decoded =
            jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
        return decoded.keys.where((key) => !key.startsWith('@')).toSet();
      }

      final en = keys('lib/core/localization/app_en.arb');
      final ar = keys('lib/core/localization/app_ar.arb');
      expect(ar, en);
      expect(en, contains('tripleSwapsTitle'));
      expect(en, contains('shareAd'));
    });

    test('native deep-link registration is present', () {
      final manifest =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, contains('flutter_deeplinking_enabled'));
      expect(manifest, contains('android:scheme="baddilha"'));
      expect(manifest, contains('android:host="ad"'));
      final plist = File('ios/Runner/Info.plist').readAsStringSync();
      expect(plist, contains('FlutterDeepLinkingEnabled'));
      expect(plist, contains('<string>baddilha</string>'));
    });

    test('firestore rules guard chain legs', () {
      final rules = File('firestore.rules').readAsStringSync();
      expect(rules, contains('chainParticipantIds'));
      expect(rules, contains('validChainFieldsOnCreate'));
      expect(rules, contains('chainSiblingRequestId'));
    });

    test('landing page bridges ?ad= into the app', () {
      final landing = File('docs/index.html').readAsStringSync();
      expect(landing, contains('sharedAd'));
      expect(landing, contains('baddilha://ad/'));
      expect(landing, contains("params.get('ad')"));
    });
  });
}
