/// Lifecycle of a swap request. Stored in Firestore by [name].
enum SwapRequestStatus { pending, accepted, rejected, cancelled }

/// One swap request, stored at `swapRequests/{id}`.
///
/// The sender offers their own ad ([senderAdId]) in exchange for the
/// receiver's ad ([receiverAdId]). Ad names/images are snapshotted so
/// the requests list renders without re-reading both ad documents.
/// Only the receiver may accept/reject a pending request and only the
/// sender may cancel it; the Firestore rules enforce the same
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
    this.createdAt = '',
    this.updatedAt = '',
  });

  static SwapRequestStatus statusFromName(String? name) {
    return SwapRequestStatus.values.firstWhere(
      (value) => value.name == name,
      orElse: () => SwapRequestStatus.pending,
    );
  }

  factory SwapRequestModel.fromFireStore(
    String id,
    Map<String, dynamic> data,
  ) {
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
      createdAt: data['createdAt']?.toString() ?? '',
      updatedAt: data['updatedAt']?.toString() ?? '',
    );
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
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  bool get isPending => status == SwapRequestStatus.pending;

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
      SwapRequestStatus.pending => false,
    };
  }

  SwapRequestModel copyWith({SwapRequestStatus? status, String? updatedAt}) {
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
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
