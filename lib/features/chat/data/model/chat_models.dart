/// In-app chat between the two parties of an accepted swap request.
///
/// One chat document per swap request, stored at `chats/{swapRequestId}`
/// (the deterministic id means a request can never grow two chats),
/// with its messages in `chats/{swapRequestId}/messages/{id}`. The
/// chat document carries the list summary (last message, per-user
/// unread counters) so the conversations list renders from one query;
/// the Firestore rules allow only the two parties to read or write,
/// only the sender to move the summary forward, and nobody to edit or
/// delete a message.
library;

/// Kind of a chat message. Stored in Firestore by [name].
enum ChatMessageType { text, image, location }

/// One conversation summary, stored at `chats/{swapRequestId}`.
class ChatModel {
  final String id;
  final String swapRequestId;
  final String senderId;
  final String receiverId;
  final List<String> participantIds;
  final String senderAdName;
  final String receiverAdName;
  final String senderAdImage;
  final String receiverAdImage;

  /// Last message preview for the conversations list. For image and
  /// location messages [lastMessageText] stays empty and the list
  /// shows a localized label from [lastMessageType] instead.
  final String lastMessageText;
  final ChatMessageType? lastMessageType;
  final String lastMessageSenderId;
  final String lastMessageAt;

  /// Unread message count per participant uid.
  final Map<String, int> unreadCounts;

  final String createdAt;
  final String updatedAt;

  const ChatModel({
    required this.id,
    required this.swapRequestId,
    required this.senderId,
    required this.receiverId,
    required this.participantIds,
    this.senderAdName = '',
    this.receiverAdName = '',
    this.senderAdImage = '',
    this.receiverAdImage = '',
    this.lastMessageText = '',
    this.lastMessageType,
    this.lastMessageSenderId = '',
    this.lastMessageAt = '',
    this.unreadCounts = const {},
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory ChatModel.fromFireStore(String id, Map<String, dynamic> data) {
    final rawUnread = data['unreadCounts'];
    return ChatModel(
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
      lastMessageText: data['lastMessageText']?.toString() ?? '',
      lastMessageType: ChatMessageModel.typeFromName(
        data['lastMessageType']?.toString(),
      ),
      lastMessageSenderId: data['lastMessageSenderId']?.toString() ?? '',
      lastMessageAt: data['lastMessageAt']?.toString() ?? '',
      unreadCounts: rawUnread is Map
          ? rawUnread.map(
              (key, value) =>
                  MapEntry(key.toString(), value is num ? value.toInt() : 0),
            )
          : const {},
      createdAt: data['createdAt']?.toString() ?? '',
      updatedAt: data['updatedAt']?.toString() ?? '',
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
      'lastMessageText': lastMessageText,
      'lastMessageType': lastMessageType?.name ?? '',
      'lastMessageSenderId': lastMessageSenderId,
      'lastMessageAt': lastMessageAt,
      'unreadCounts': unreadCounts,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  bool isParty(String? uid) =>
      uid != null && uid.isNotEmpty && participantIds.contains(uid);

  String otherPartyId(String? uid) => uid == senderId ? receiverId : senderId;

  int unreadFor(String? uid) => uid == null ? 0 : (unreadCounts[uid] ?? 0);

  /// Sort key for the conversations list: last activity first.
  String get sortKey => lastMessageAt.isNotEmpty ? lastMessageAt : createdAt;

  ChatModel copyWith({
    String? lastMessageText,
    ChatMessageType? lastMessageType,
    String? lastMessageSenderId,
    String? lastMessageAt,
    Map<String, int>? unreadCounts,
    String? updatedAt,
  }) {
    return ChatModel(
      id: id,
      swapRequestId: swapRequestId,
      senderId: senderId,
      receiverId: receiverId,
      participantIds: participantIds,
      senderAdName: senderAdName,
      receiverAdName: receiverAdName,
      senderAdImage: senderAdImage,
      receiverAdImage: receiverAdImage,
      lastMessageText: lastMessageText ?? this.lastMessageText,
      lastMessageType: lastMessageType ?? this.lastMessageType,
      lastMessageSenderId: lastMessageSenderId ?? this.lastMessageSenderId,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCounts: unreadCounts ?? this.unreadCounts,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// One message, stored at `chats/{swapRequestId}/messages/{id}`.
///
/// A message is exactly one of: [ChatMessageType.text] ([text]),
/// [ChatMessageType.image] ([imageUrl], a Cloudinary URL from the
/// existing unsigned upload service), or [ChatMessageType.location]
/// (a meeting place typed by the user in [locationText], with
/// optional hand-entered [latitude]/[longitude] — no maps or
/// location packages by design).
class ChatMessageModel {
  final String id;
  final String senderId;
  final ChatMessageType type;
  final String text;
  final String imageUrl;
  final String locationText;
  final double? latitude;
  final double? longitude;

  /// ISO-8601 creation time, matching the rest of the app.
  final String createdAt;

  const ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.type,
    this.text = '',
    this.imageUrl = '',
    this.locationText = '',
    this.latitude,
    this.longitude,
    this.createdAt = '',
  });

  static const int maxTextLength = 2000;
  static const int maxLocationTextLength = 300;

  static ChatMessageType? typeFromName(String? name) {
    for (final value in ChatMessageType.values) {
      if (value.name == name) return value;
    }
    return null;
  }

  factory ChatMessageModel.fromFireStore(String id, Map<String, dynamic> data) {
    double? asDouble(Object? value) => value is num ? value.toDouble() : null;
    return ChatMessageModel(
      id: id,
      senderId: data['senderId']?.toString() ?? '',
      type: typeFromName(data['type']?.toString()) ?? ChatMessageType.text,
      text: data['text']?.toString() ?? '',
      imageUrl: data['imageUrl']?.toString() ?? '',
      locationText: data['locationText']?.toString() ?? '',
      latitude: asDouble(data['latitude']),
      longitude: asDouble(data['longitude']),
      createdAt: data['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toFireStore() {
    return {
      'senderId': senderId,
      'type': type.name,
      'text': text,
      'imageUrl': imageUrl,
      'locationText': locationText,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      'createdAt': createdAt,
    };
  }

  bool isMine(String? uid) => uid != null && senderId == uid;

  /// Whether a draft of [type] may be sent. Mirrors the Firestore
  /// rules so the UI refuses exactly what the server would refuse.
  static bool isValidDraft({
    required ChatMessageType type,
    String text = '',
    String imageUrl = '',
    String locationText = '',
    double? latitude,
    double? longitude,
  }) {
    return switch (type) {
      ChatMessageType.text =>
        text.trim().isNotEmpty && text.trim().length <= maxTextLength,
      ChatMessageType.image =>
        imageUrl.startsWith('https://') && imageUrl.length <= 1000,
      ChatMessageType.location => locationText.trim().isNotEmpty &&
          locationText.trim().length <= maxLocationTextLength &&
          isValidCoordinates(latitude, longitude),
    };
  }

  /// Coordinates are optional, but when present both must be present
  /// and inside the real latitude/longitude ranges.
  static bool isValidCoordinates(double? latitude, double? longitude) {
    if (latitude == null && longitude == null) return true;
    if (latitude == null || longitude == null) return false;
    return latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }

  /// Parses hand-typed coordinates ("30.0444, 31.2357" or two fields
  /// already split). Returns null when the text is not a valid pair;
  /// empty text means "no coordinates" and returns (null, null)
  /// through [parseCoordinatePairOrEmpty] instead.
  static (double, double)? parseCoordinatePair(String input) {
    final parts = input.split(RegExp(r'[,\s]+'))
      ..removeWhere((part) => part.isEmpty);
    if (parts.length != 2) return null;
    final latitude = double.tryParse(parts[0]);
    final longitude = double.tryParse(parts[1]);
    if (latitude == null || longitude == null) return null;
    if (!isValidCoordinates(latitude, longitude)) return null;
    return (latitude, longitude);
  }
}
