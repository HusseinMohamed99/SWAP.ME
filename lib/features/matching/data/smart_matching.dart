import 'package:swap_me/features/ads/data/ad_lifecycle.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';

/// Phase D smart matching, computed entirely in the app from the
/// already-loaded ads (no server, no paid service).
///
/// A match is *reciprocal*: one of my available ads wants what the
/// other ad offers (its `swapProductName`/`swapCategoryName` against
/// the other ad's `productName`/`categoryName`) **and** the other
/// ad wants what mine offers. One-directional interest is not a
/// match — that is what ordinary browsing/search is for.
///
/// Scoring (higher = stronger, used only for ordering):
/// - exact product wanted, each direction: +50
/// - category wanted, each direction: +30
/// - same city (both specified): +10
/// - both pure-swap (no cash difference either side): +5
///
/// Hidden ads, swapped ads, my own ads and blocked owners' ads
/// never match.
enum MatchReason {
  exactProductBothWays,
  categoryBothWays,
  sameCity,
  pureSwapBoth,
}

class SmartMatch {
  const SmartMatch({
    required this.myAd,
    required this.theirAd,
    required this.score,
    required this.reasons,
  });

  final AdsModel myAd;
  final AdsModel theirAd;
  final int score;
  final List<MatchReason> reasons;

  /// Stable identity of this pair; the in-app alert for it uses the
  /// deterministic notification id `match_{key}`, so the same pair
  /// can never alert twice.
  String get key => '${myAd.adId}_${theirAd.adId}';

  String get notificationId => 'match_$key';
}

abstract final class SmartMatching {
  static String _norm(String value) => value.trim().toLowerCase();

  /// How much [wanter] wants [offer]: 50 exact product, 30 category,
  /// 0 no interest. An empty swap target means "not specified" and
  /// never counts as interest.
  /// Public for phase E triple chains, which score each leg of
  /// A->B->C->A with exactly the same want rules.
  static int wantScore(AdsModel wanter, AdsModel offer) {
    final swapProduct = _norm(wanter.swapProductName);
    final swapCategory = _norm(wanter.swapCategoryName);
    if (swapProduct.isNotEmpty && swapProduct == _norm(offer.productName)) {
      return 50;
    }
    if (swapCategory.isNotEmpty && swapCategory == _norm(offer.categoryName)) {
      return 30;
    }
    return 0;
  }

  /// Scores one pair, or returns null when it is not a reciprocal
  /// match (or either side is unavailable/hidden/own/blocked).
  static SmartMatch? scorePair(
    AdsModel myAd,
    AdsModel theirAd, {
    required String? viewerId,
    required Set<String> blockedIds,
  }) {
    if (viewerId == null || viewerId.isEmpty) return null;
    if (myAd.iD != viewerId || theirAd.iD == viewerId) return null;
    if (!myAd.isAvailable || !theirAd.isAvailable) return null;
    final now = DateTime.now();
    if (AdExpiry.isExpired(myAd, now) || AdExpiry.isExpired(theirAd, now)) {
      return null;
    }
    if (blockedIds.contains(theirAd.iD)) return null;
    if (myAd.adId.isEmpty || theirAd.adId.isEmpty) return null;

    final iWant = wantScore(myAd, theirAd);
    final theyWant = wantScore(theirAd, myAd);
    if (iWant == 0 || theyWant == 0) return null;

    var score = iWant + theyWant;
    final reasons = <MatchReason>[
      if (iWant == 50 && theyWant == 50)
        MatchReason.exactProductBothWays
      else
        MatchReason.categoryBothWays,
    ];
    if (myAd.cityId.isNotEmpty && myAd.cityId == theirAd.cityId) {
      score += 10;
      reasons.add(MatchReason.sameCity);
    }
    if (myAd.cashDifferenceMode == 'pure_swap' &&
        theirAd.cashDifferenceMode == 'pure_swap') {
      score += 5;
      reasons.add(MatchReason.pureSwapBoth);
    }
    return SmartMatch(
      myAd: myAd,
      theirAd: theirAd,
      score: score,
      reasons: reasons,
    );
  }

  /// All matches for me, strongest first (newest other ad breaks
  /// ties). One entry per other ad: when several of my ads match the
  /// same ad, only the strongest pairing is kept.
  static List<SmartMatch> findMatches({
    required List<AdsModel> myAds,
    required List<AdsModel> allAds,
    required String? viewerId,
    required Set<String> blockedIds,
  }) {
    final bestByTheirAd = <String, SmartMatch>{};
    for (final myAd in myAds) {
      for (final theirAd in allAds) {
        final match = scorePair(
          myAd,
          theirAd,
          viewerId: viewerId,
          blockedIds: blockedIds,
        );
        if (match == null) continue;
        final existing = bestByTheirAd[theirAd.adId];
        if (existing == null || match.score > existing.score) {
          bestByTheirAd[theirAd.adId] = match;
        }
      }
    }
    final matches = bestByTheirAd.values.toList()
      ..sort((a, b) {
        final byScore = b.score.compareTo(a.score);
        if (byScore != 0) return byScore;
        return b.theirAd.dateTime.compareTo(a.theirAd.dateTime);
      });
    return matches;
  }

  /// Matches that have not alerted yet: their deterministic
  /// notification id is not among [existingNotificationIds].
  static List<SmartMatch> newMatches(
    List<SmartMatch> matches,
    Set<String> existingNotificationIds,
  ) {
    return matches
        .where(
            (match) => !existingNotificationIds.contains(match.notificationId))
        .toList();
  }
}
