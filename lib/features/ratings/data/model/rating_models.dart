/// Completion records and star ratings for finished swaps.
///
/// Two public-read collections (signed-in users only), because a
/// user's profile document itself stays owner-only in the rules:
///
/// - `completedSwaps/{swapRequestId}` — written once, by a party,
///   when both parties confirmed the swap. It is the successful-swap
///   history and the count shown on profiles and ad pages.
/// - `ratings/{swapRequestId}_{raterId}` — one 1–5 star rating (with
///   an optional comment) per party per completed swap. The
///   deterministic id plus create-only rules make a second rating
///   for the same swap impossible.
///
/// The Firestore rules verify against the real swap request that the
/// writer is a party, the swap is completed, and the ratee is the
/// other party; nobody can edit or delete either record afterwards.
library;

/// One finished swap, stored at `completedSwaps/{swapRequestId}`.
class CompletedSwapModel {
  final String id;
  final String swapRequestId;
  final String senderId;
  final String receiverId;
  final List<String> participantIds;
  final String senderAdName;
  final String receiverAdName;
  final String senderAdImage;
  final String receiverAdImage;
  final String completedAt;

  const CompletedSwapModel({
    required this.id,
    required this.swapRequestId,
    required this.senderId,
    required this.receiverId,
    required this.participantIds,
    this.senderAdName = '',
    this.receiverAdName = '',
    this.senderAdImage = '',
    this.receiverAdImage = '',
    this.completedAt = '',
  });

  factory CompletedSwapModel.fromFireStore(
    String id,
    Map<String, dynamic> data,
  ) {
    return CompletedSwapModel(
      id: id,
      swapRequestId: data['swapRequestId']?.toString() ?? id,
      senderId: data['senderId']?.toString() ?? '',
      receiverId: data['receiverId']?.toString() ?? '',
      participantIds: (data['participantIds'] as List<dynamic>? ?? const [])
          .map((value) => value.toString())
          .toList(),
      senderAdName: data['senderAdName']?.toString() ?? '',
      receiverAdName: data['receiverAdName']?.toString() ?? '',
      senderAdImage: data['senderAdImage']?.toString() ?? '',
      receiverAdImage: data['receiverAdImage']?.toString() ?? '',
      completedAt: data['completedAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toFireStore() {
    return {
      'swapRequestId': swapRequestId,
      'senderId': senderId,
      'receiverId': receiverId,
      'participantIds': participantIds,
      'senderAdName': senderAdName,
      'receiverAdName': receiverAdName,
      'senderAdImage': senderAdImage,
      'receiverAdImage': receiverAdImage,
      'completedAt': completedAt,
    };
  }

  bool isParty(String? uid) =>
      uid != null && uid.isNotEmpty && participantIds.contains(uid);
}

/// One star rating, stored at `ratings/{swapRequestId}_{raterId}`.
class RatingModel {
  final String id;
  final String swapRequestId;
  final String raterId;
  final String rateeId;

  /// 1..5.
  final int stars;

  /// Optional free-text comment (may be empty).
  final String comment;

  /// Snapshot of the rater's display name, so the ratee's profile
  /// can show who rated them without reading their profile document.
  final String raterName;

  final String createdAt;

  const RatingModel({
    required this.id,
    required this.swapRequestId,
    required this.raterId,
    required this.rateeId,
    required this.stars,
    this.comment = '',
    this.raterName = '',
    this.createdAt = '',
  });

  static const int minStars = 1;
  static const int maxStars = 5;
  static const int maxCommentLength = 500;

  /// The one document id a rater may ever create for a swap.
  static String documentId(String swapRequestId, String raterId) =>
      '${swapRequestId}_$raterId';

  static bool isValidStars(int stars) => stars >= minStars && stars <= maxStars;

  static bool isValidDraft({required int stars, String comment = ''}) =>
      isValidStars(stars) && comment.trim().length <= maxCommentLength;

  factory RatingModel.fromFireStore(String id, Map<String, dynamic> data) {
    final rawStars = data['stars'];
    return RatingModel(
      id: id,
      swapRequestId: data['swapRequestId']?.toString() ?? '',
      raterId: data['raterId']?.toString() ?? '',
      rateeId: data['rateeId']?.toString() ?? '',
      stars: rawStars is num ? rawStars.toInt() : 0,
      comment: data['comment']?.toString() ?? '',
      raterName: data['raterName']?.toString() ?? '',
      createdAt: data['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toFireStore() {
    return {
      'swapRequestId': swapRequestId,
      'raterId': raterId,
      'rateeId': rateeId,
      'stars': stars,
      'comment': comment,
      'raterName': raterName,
      'createdAt': createdAt,
    };
  }
}

/// Aggregated public stats for one user: average stars, how many
/// ratings, how many successful swaps, plus the history itself.
/// Computed client-side from the public collections; nothing is
/// denormalized, so the numbers can never drift from the records.
class UserRatingStats {
  final String uid;
  final double averageStars;
  final int ratingsCount;
  final int completedSwapsCount;
  final List<RatingModel> ratings;
  final List<CompletedSwapModel> completedSwaps;

  const UserRatingStats({
    required this.uid,
    this.averageStars = 0,
    this.ratingsCount = 0,
    this.completedSwapsCount = 0,
    this.ratings = const [],
    this.completedSwaps = const [],
  });

  bool get hasRatings => ratingsCount > 0;

  /// Average with one decimal, e.g. `4.5`; empty when unrated so
  /// the UI can show an honest "no ratings yet" instead of 0.0.
  String get averageLabel => hasRatings ? averageStars.toStringAsFixed(1) : '';

  factory UserRatingStats.fromRecords({
    required String uid,
    required List<RatingModel> ratings,
    required List<CompletedSwapModel> completedSwaps,
  }) {
    final mine = ratings.where((rating) => rating.rateeId == uid).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final swaps = completedSwaps.where((swap) => swap.isParty(uid)).toList()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    final total = mine.fold<int>(0, (sum, rating) => sum + rating.stars);
    return UserRatingStats(
      uid: uid,
      averageStars: mine.isEmpty ? 0 : total / mine.length,
      ratingsCount: mine.length,
      completedSwapsCount: swaps.length,
      ratings: mine,
      completedSwaps: swaps,
    );
  }
}
