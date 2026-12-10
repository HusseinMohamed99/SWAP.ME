import 'package:swap_me/features/ads/data/ad_lifecycle.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/matching/data/smart_matching.dart';
import 'package:swap_me/features/swap_requests/data/model/swap_request_model.dart';

/// Phase E triple swaps («مقايضة ثلاثية»), computed in the app from
/// the already-loaded ads, exactly like phase D smart matching.
///
/// A proposed chain is A (me) -> B -> C -> A:
/// - my ad wants what B's ad offers,
/// - B's ad wants what C's ad offers,
/// - C's ad wants what my ad offers.
/// Goods therefore flow B -> A, C -> B and A -> C: everyone gives
/// their own item to one party and receives from another. That is
/// what makes a three-way swap possible when no pair is reciprocal.
///
/// Starting a chain creates two linked swap requests (the two
/// consent legs, sharing one `chainId`): the initiator A asks B and
/// asks C. A has already consented by starting. Each leg names the
/// item its receiver gives (`receiverAdId`) and the item they
/// receive (`senderAdId`): leg 1 (A->B) names C's ad as what B
/// receives and B's ad as what B gives; leg 2 (A->C) names A's ad
/// as what C receives and C's ad as what C gives.
///
/// Honest limits (no server, no Functions): acceptance is not
/// atomic across the two legs. Ads are marked `swapped` only once
/// BOTH legs are accepted (the Firestore rules refuse the marking
/// before that), and if one party rejects/cancels the chain is
/// cancelled as a whole — the still-pending leg is cancelled by
/// whichever participant's client notices first, and an
/// already-accepted leg is shown as part of a cancelled chain
/// rather than pretending it completed. Chain legs do not use the
/// pairwise confirm/rate flow; once both accept, the A-B and A-C
/// chats open to arrange the handovers (B and C have no direct
/// chat — documented in the README).
enum TripleChainReason {
  exactProductAllWays,
  categoryAllWays,
  sameCityAll,
  pureSwapAll,
}

/// One proposed chain, strongest first in [TripleSwap.findChains].
class TripleChainProposal {
  const TripleChainProposal({
    required this.myAd,
    required this.secondAd,
    required this.thirdAd,
    required this.score,
    required this.legScores,
    required this.reasons,
  });

  /// A's ad (mine): wants [secondAd], is wanted by [thirdAd].
  final AdsModel myAd;

  /// B's ad: wanted by me, wants [thirdAd].
  final AdsModel secondAd;

  /// C's ad: wanted by B, wants my ad.
  final AdsModel thirdAd;

  final int score;

  /// Want score per leg, in chain order: me->B, B->C, C->me
  /// (50 exact product, 30 category).
  final List<int> legScores;

  final List<TripleChainReason> reasons;

  List<AdsModel> get ads => [myAd, secondAd, thirdAd];

  List<String> get adIds => ads.map((ad) => ad.adId).toList();

  List<String> get participantIds => ads.map((ad) => ad.iD).toList();

  /// Stable identity of this exact trio, for de-duplication.
  String get key => adIds.join('_');
}

/// Lifecycle of a started chain, derived from its two legs.
enum TripleChainState {
  /// Neither leg accepted yet.
  pending,

  /// One leg accepted, the other still pending. Nothing is marked
  /// swapped yet — that only happens on [fullyAccepted].
  partiallyAccepted,

  /// Both legs accepted: the three ads are (being) marked swapped
  /// and the A-B / A-C chats open.
  fullyAccepted,

  /// A leg was rejected or cancelled. The chain is over, honestly:
  /// no ad is marked swapped for it.
  cancelled,
}

/// A started chain: its two legs grouped by `chainId`.
class TripleChainGroup {
  const TripleChainGroup({required this.chainId, required this.legs});

  final String chainId;

  /// The legs we could load (normally both; a participant can read
  /// both legs under the phase E rules).
  final List<SwapRequestModel> legs;

  SwapRequestModel? get firstLeg => _leg('1');
  SwapRequestModel? get secondLeg => _leg('2');

  SwapRequestModel? _leg(String leg) {
    for (final request in legs) {
      if (request.chainLeg == leg) return request;
    }
    return null;
  }

  TripleChainState get state => TripleSwap.chainState(legs);

  bool get isActive =>
      state == TripleChainState.pending ||
      state == TripleChainState.partiallyAccepted;

  String get initiatorId => legs.isEmpty ? '' : legs.first.chainInitiatorId;

  List<String> get participantIds =>
      legs.isEmpty ? const [] : legs.first.chainParticipantIds;

  List<String> get adIds => legs.isEmpty ? const [] : legs.first.chainAdIds;

  List<String> get adNames => legs.isEmpty ? const [] : legs.first.chainAdNames;

  String get createdAt => legs.isEmpty ? '' : legs.first.createdAt;

  /// The leg [uid] still has to decide on, if any.
  SwapRequestModel? pendingLegFor(String? uid) {
    for (final leg in legs) {
      if (leg.isPending && leg.receiverId == uid) return leg;
    }
    return null;
  }
}

abstract final class TripleSwap {
  /// All proposed chains for me, strongest first, capped at [limit].
  /// Hidden/swapped ads, my own ads as B/C, blocked owners and any
  /// trio reusing an owner or an ad never propose. When several of
  /// my ads complete a chain with the same B and C, only the
  /// strongest trio is kept.
  static List<TripleChainProposal> findChains({
    required List<AdsModel> myAds,
    required List<AdsModel> allAds,
    required String? viewerId,
    required Set<String> blockedIds,
    int limit = 20,
  }) {
    if (viewerId == null || viewerId.isEmpty) return const [];
    final now = DateTime.now();
    final others = allAds
        .where((ad) =>
            ad.isAvailable &&
            !AdExpiry.isExpired(ad, now) &&
            ad.adId.isNotEmpty &&
            ad.iD.isNotEmpty &&
            ad.iD != viewerId &&
            !blockedIds.contains(ad.iD))
        .toList();
    final bestBySecondThird = <String, TripleChainProposal>{};
    for (final myAd in myAds) {
      if (!myAd.isAvailable ||
          AdExpiry.isExpired(myAd, now) ||
          myAd.iD != viewerId ||
          myAd.adId.isEmpty) {
        continue;
      }
      for (final secondAd in others) {
        final iWantSecond = SmartMatching.wantScore(myAd, secondAd);
        if (iWantSecond == 0) continue;
        for (final thirdAd in others) {
          if (thirdAd.iD == secondAd.iD || thirdAd.adId == secondAd.adId) {
            continue;
          }
          final secondWantsThird = SmartMatching.wantScore(secondAd, thirdAd);
          if (secondWantsThird == 0) continue;
          final thirdWantsMine = SmartMatching.wantScore(thirdAd, myAd);
          if (thirdWantsMine == 0) continue;
          final legScores = [iWantSecond, secondWantsThird, thirdWantsMine];
          var score = legScores.fold(0, (sum, leg) => sum + leg);
          final reasons = <TripleChainReason>[
            if (legScores.every((leg) => leg == 50))
              TripleChainReason.exactProductAllWays
            else
              TripleChainReason.categoryAllWays,
          ];
          if (myAd.cityId.isNotEmpty &&
              myAd.cityId == secondAd.cityId &&
              myAd.cityId == thirdAd.cityId) {
            score += 10;
            reasons.add(TripleChainReason.sameCityAll);
          }
          if ([myAd, secondAd, thirdAd]
              .every((ad) => ad.cashDifferenceMode == 'pure_swap')) {
            score += 5;
            reasons.add(TripleChainReason.pureSwapAll);
          }
          final proposal = TripleChainProposal(
            myAd: myAd,
            secondAd: secondAd,
            thirdAd: thirdAd,
            score: score,
            legScores: legScores,
            reasons: reasons,
          );
          final dedupeKey = '${secondAd.adId}_${thirdAd.adId}';
          final existing = bestBySecondThird[dedupeKey];
          if (existing == null || proposal.score > existing.score) {
            bestBySecondThird[dedupeKey] = proposal;
          }
        }
      }
    }
    final chains = bestBySecondThird.values.toList()
      ..sort((a, b) {
        final byScore = b.score.compareTo(a.score);
        if (byScore != 0) return byScore;
        return b.secondAd.dateTime.compareTo(a.secondAd.dateTime);
      });
    return chains.take(limit).toList();
  }

  /// Derives the chain state from its legs. Any rejected/cancelled
  /// leg cancels the whole chain; both legs accepted (or completed,
  /// which chain legs should never reach) is fully accepted.
  static TripleChainState chainState(List<SwapRequestModel> legs) {
    if (legs.any((leg) =>
        leg.status == SwapRequestStatus.rejected ||
        leg.status == SwapRequestStatus.cancelled)) {
      return TripleChainState.cancelled;
    }
    final accepted =
        legs.where((leg) => leg.isAccepted || leg.isCompleted).length;
    if (legs.length >= 2 && accepted >= 2) {
      return TripleChainState.fullyAccepted;
    }
    if (accepted == 1) return TripleChainState.partiallyAccepted;
    return TripleChainState.pending;
  }

  /// Groups chain legs by `chainId`, newest chain first. Plain
  /// (non-chain) requests are ignored.
  static List<TripleChainGroup> groupChains(
    Iterable<SwapRequestModel> requests,
  ) {
    final byChain = <String, List<SwapRequestModel>>{};
    for (final request in requests) {
      if (!request.isChainLeg) continue;
      byChain.putIfAbsent(request.chainId, () => []).add(request);
    }
    final groups = byChain.entries
        .map((entry) => TripleChainGroup(
              chainId: entry.key,
              legs: entry.value
                ..sort((a, b) => a.chainLeg.compareTo(b.chainLeg)),
            ))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return groups;
  }
}
