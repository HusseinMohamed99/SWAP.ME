/// Lifecycle of a swap request. Stored in Firestore by [name].
enum SwapRequestStatus { pending, accepted, rejected, cancelled, completed }

/// One swap request, stored at `swapRequests/{id}`.
///
/// The sender offers their own ad ([senderAdId]) in exchange for the
/// receiver's ad ([receiverAdId]). Ad names/images are snapshotted so
/// the requests list renders without re-reading both ad documents.
/// Only the receiver may accept/reject a pending request and only the
/// sender may cancel it. After acceptance the two parties chat, each
/// confirms the swap happened, and the second confirmation completes
/// it and opens star ratings. The Firestore rules enforce the same
/// transitions server-side.
class SwapRequestModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String senderAdId;
  final String receiverAdId;
  final String senderAdName;
  final String receiverAdName;
  final String senderAdImage;
  final String receiverAdImage;
  final String message;
  final SwapRequestStatus status;

  /// ISO-8601 time each party confirmed "the swap happened"
  /// ('' until they do). The second confirmation completes the
  /// swap: [status] becomes [SwapRequestStatus.completed].
  final String senderConfirmedAt;
  final String receiverConfirmedAt;
  final String completedAt;

  /// Phase E triple-swap chain fields (''/empty on a plain pairwise
  /// request). A started chain is two legs sharing [chainId], with
  /// deterministic ids `{chainId}_1` and `{chainId}_2`; each leg
  /// names its sibling in [chainSiblingRequestId] so the client and
  /// the Firestore rules can check the other leg without a query.
  /// [chainParticipantIds] and [chainAdIds]/[chainAdNames] are in
  /// chain order [A (initiator), B, C]. See triple_swap.dart for
  /// the goods flow and the honest non-atomic limits.
  final String chainId;
  final String chainLeg;
  final String chainSiblingRequestId;
  final String chainInitiatorId;
  final List<String> chainParticipantIds;
  final List<String> chainAdIds;
  final List<String> chainAdNames;

  /// ISO-8601 timestamps, matching how ads store `dateTime`.
  final String createdAt;
  final String updatedAt;

  const SwapRequestModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.senderAdId,
    required this.receiverAdId,
    this.senderAdName = '',
    this.receiverAdName = '',
    this.senderAdImage = '',
    this.receiverAdImage = '',
    this.message = '',
    this.status = SwapRequestStatus.pending,
    this.senderConfirmedAt = '',
    this.receiverConfirmedAt = '',
    this.completedAt = '',
    this.createdAt = '',
    this.updatedAt = '',
    this.chainId = '',
    this.chainLeg = '',
    this.chainSiblingRequestId = '',
    this.chainInitiatorId = '',
    this.chainParticipantIds = const [],
    this.chainAdIds = const [],
    this.chainAdNames = const [],
  });

  static SwapRequestStatus statusFromName(String? name) {
    return SwapRequestStatus.values.firstWhere(
      (value) => value.name == name,
      orElse: () => SwapRequestStatus.pending,
    );
  }

  factory SwapRequestModel.fromFireStore(String id, Map<String, dynamic> data) {
    return SwapRequestModel(
      id: id,
      senderId: data['senderId']?.toString() ?? '',
      receiverId: data['receiverId']?.toString() ?? '',
      senderAdId: data['senderAdId']?.toString() ?? '',
      receiverAdId: data['receiverAdId']?.toString() ?? '',
      senderAdName: data['senderAdName']?.toString() ?? '',
      receiverAdName: data['receiverAdName']?.toString() ?? '',
      senderAdImage: data['senderAdImage']?.toString() ?? '',
      receiverAdImage: data['receiverAdImage']?.toString() ?? '',
      message: data['message']?.toString() ?? '',
      status: statusFromName(data['status']?.toString()),
      senderConfirmedAt: data['senderConfirmedAt']?.toString() ?? '',
      receiverConfirmedAt: data['receiverConfirmedAt']?.toString() ?? '',
      completedAt: data['completedAt']?.toString() ?? '',
      createdAt: data['createdAt']?.toString() ?? '',
      updatedAt: data['updatedAt']?.toString() ?? '',
      chainId: data['chainId']?.toString() ?? '',
      chainLeg: data['chainLeg']?.toString() ?? '',
      chainSiblingRequestId: data['chainSiblingRequestId']?.toString() ?? '',
      chainInitiatorId: data['chainInitiatorId']?.toString() ?? '',
      chainParticipantIds: _stringList(data['chainParticipantIds']),
      chainAdIds: _stringList(data['chainAdIds']),
      chainAdNames: _stringList(data['chainAdNames']),
    );
  }

  static List<String> _stringList(Object? value) {
    if (value is! List) return const [];
    return value.map((item) => item.toString()).toList();
  }

  Map<String, dynamic> toFireStore() {
    return {
      'senderId': senderId,
      'receiverId': receiverId,
      'senderAdId': senderAdId,
      'receiverAdId': receiverAdId,
      'senderAdName': senderAdName,
      'receiverAdName': receiverAdName,
      'senderAdImage': senderAdImage,
      'receiverAdImage': receiverAdImage,
      'message': message,
      'status': status.name,
      'senderConfirmedAt': senderConfirmedAt,
      'receiverConfirmedAt': receiverConfirmedAt,
      'completedAt': completedAt,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      // Always written (empty on pairwise requests) so the rules
      // can validate one stable shape.
      'chainId': chainId,
      'chainLeg': chainLeg,
      'chainSiblingRequestId': chainSiblingRequestId,
      'chainInitiatorId': chainInitiatorId,
      'chainParticipantIds': chainParticipantIds,
      'chainAdIds': chainAdIds,
      'chainAdNames': chainAdNames,
    };
  }

  bool get isChainLeg => chainId.isNotEmpty;

  bool isChainParticipant(String? uid) =>
      uid != null && uid.isNotEmpty && chainParticipantIds.contains(uid);

  bool get isPending => status == SwapRequestStatus.pending;

  bool get isAccepted => status == SwapRequestStatus.accepted;

  bool get isCompleted => status == SwapRequestStatus.completed;

  bool isParty(String? uid) =>
      uid != null && uid.isNotEmpty && (senderId == uid || receiverId == uid);

  /// The other party's uid, relative to [uid].
  String otherPartyId(String? uid) => uid == senderId ? receiverId : senderId;

  /// Chat opens once the request is accepted and stays open after
  /// completion (to arrange rating / follow-up). Parties only.
  bool canChatBy(String? uid) => (isAccepted || isCompleted) && isParty(uid);

  bool confirmedBy(String? uid) {
    if (uid == senderId) return senderConfirmedAt.isNotEmpty;
    if (uid == receiverId) return receiverConfirmedAt.isNotEmpty;
    return false;
  }

  bool get bothConfirmed =>
      senderConfirmedAt.isNotEmpty && receiverConfirmedAt.isNotEmpty;

  /// A party who has not confirmed yet may confirm an accepted swap.
  /// Chain legs never confirm pairwise: a three-way handover has
  /// no single "the swap happened" pair, so completion/ratings
  /// stay a pairwise-only flow (rules enforce this too).
  bool canConfirmBy(String? uid) =>
      !isChainLeg && isAccepted && isParty(uid) && !confirmedBy(uid);

  /// Rating opens only after completion, once per party; whether
  /// this party already rated is checked against the ratings
  /// collection (deterministic document id) by the caller.
  bool canRateBy(String? uid, {required bool alreadyRated}) =>
      isCompleted && isParty(uid) && !alreadyRated;

  /// The Firestore fields [uid]'s confirmation writes at [now]:
  /// only their own confirmation stamp, plus — when the other party
  /// already confirmed — the completion itself. Empty when [uid]
  /// may not confirm. Mirrors the Firestore rules exactly.
  Map<String, dynamic> confirmationUpdate(String? uid, String now) {
    if (!canConfirmBy(uid)) return const {};
    final completes = confirmedBy(otherPartyId(uid));
    return {
      if (uid == senderId)
        'senderConfirmedAt': now
      else
        'receiverConfirmedAt': now,
      if (completes) ...{
        'status': SwapRequestStatus.completed.name,
        'completedAt': now,
      },
      'updatedAt': now,
    };
  }

  bool isIncomingFor(String? uid) => uid != null && receiverId == uid;

  bool isOutgoingFor(String? uid) => uid != null && senderId == uid;

  /// The receiver decides on a pending request.
  bool canRespondBy(String? uid) => isPending && isIncomingFor(uid);

  /// The sender may withdraw their own pending request.
  bool canCancelBy(String? uid) => isPending && isOutgoingFor(uid);

  /// Whether [uid] may move this request to [next]. Mirrors the
  /// Firestore rules: pending -> accepted/rejected by the receiver,
  /// pending -> cancelled by the sender, nothing else.
  bool canTransitionTo(SwapRequestStatus next, String? uid) {
    if (!isPending) return false;
    return switch (next) {
      SwapRequestStatus.accepted ||
      SwapRequestStatus.rejected =>
        isIncomingFor(uid),
      SwapRequestStatus.cancelled => isOutgoingFor(uid),
      // Completion happens through confirmation, never directly.
      SwapRequestStatus.pending || SwapRequestStatus.completed => false,
    };
  }

  SwapRequestModel copyWith({
    SwapRequestStatus? status,
    String? senderConfirmedAt,
    String? receiverConfirmedAt,
    String? completedAt,
    String? updatedAt,
  }) {
    return SwapRequestModel(
      id: id,
      senderId: senderId,
      receiverId: receiverId,
      senderAdId: senderAdId,
      receiverAdId: receiverAdId,
      senderAdName: senderAdName,
      receiverAdName: receiverAdName,
      senderAdImage: senderAdImage,
      receiverAdImage: receiverAdImage,
      message: message,
      status: status ?? this.status,
      senderConfirmedAt: senderConfirmedAt ?? this.senderConfirmedAt,
      receiverConfirmedAt: receiverConfirmedAt ?? this.receiverConfirmedAt,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      chainId: chainId,
      chainLeg: chainLeg,
      chainSiblingRequestId: chainSiblingRequestId,
      chainInitiatorId: chainInitiatorId,
      chainParticipantIds: chainParticipantIds,
      chainAdIds: chainAdIds,
      chainAdNames: chainAdNames,
    );
  }
}
