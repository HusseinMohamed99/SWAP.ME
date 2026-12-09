/// One in-app notification, stored at
/// `users/{uid}/notifications/{id}`.
///
/// Written by the sender of an event (a swap request in phase 4) or by
/// the owner themselves; read and marked read only by the owner. The
/// Firestore rules enforce exactly that.
class NotificationModel {
  final String id;
  final String title;
  final String body;

  /// Event kind, e.g. `swap_request`, `system`. Free-form so new event
  /// kinds do not need a model change.
  final String type;

  /// Related ad document id, when the notification is about an ad.
  final String adId;

  /// Uid of the user who caused the event ('' for system notices).
  final String senderId;

  /// Related swap request / chat (chat id == swap request id), when
  /// the notification is about a chat message, a completion or a
  /// rating. '' otherwise; older documents simply lack the fields.
  final String swapRequestId;
  final String chatId;

  final bool isRead;

  /// ISO-8601 creation time, matching how ads store `dateTime`.
  final String createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    this.type = 'system',
    this.adId = '',
    this.senderId = '',
    this.swapRequestId = '',
    this.chatId = '',
    this.isRead = false,
    this.createdAt = '',
  });

  factory NotificationModel.fromFireStore(
    String id,
    Map<String, dynamic> data,
  ) {
    return NotificationModel(
      id: id,
      title: data['title']?.toString() ?? '',
      body: data['body']?.toString() ?? '',
      type: data['type']?.toString() ?? 'system',
      adId: data['adId']?.toString() ?? '',
      senderId: data['senderId']?.toString() ?? '',
      swapRequestId: data['swapRequestId']?.toString() ?? '',
      chatId: data['chatId']?.toString() ?? '',
      isRead: data['isRead'] == true,
      createdAt: data['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toFireStore() {
    return {
      'title': title,
      'body': body,
      'type': type,
      'adId': adId,
      'senderId': senderId,
      'swapRequestId': swapRequestId,
      'chatId': chatId,
      'isRead': isRead,
      'createdAt': createdAt,
    };
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      title: title,
      body: body,
      type: type,
      adId: adId,
      senderId: senderId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }
}
