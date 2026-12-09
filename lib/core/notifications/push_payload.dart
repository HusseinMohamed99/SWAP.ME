import 'dart:convert';

/// Where tapping a push/local notification should take the user.
/// Decided purely from the payload's `type`, so it is unit-testable
/// without Firebase.
enum PushDestination {
  swapRequests,
  chat,
  matches,
  savedSearches,
  notifications
}

/// The data payload a future server sender must attach to every FCM
/// message for this app (documented in the README):
///
/// ```json
/// {
///   "type": "swap_request | swap_request_accepted | chat_message |
///            smart_match | saved_search | ...",
///   "adId": "<ad document id, when relevant>",
///   "swapRequestId": "<request id, when relevant>",
///   "chatId": "<chat id == swap request id, when relevant>"
/// }
/// ```
///
/// Title/body travel in the FCM `notification` block. No server key
/// or credential ever lives in the app: sending requires a trusted
/// server / Cloud Functions, which is intentionally not faked here.
class PushPayload {
  const PushPayload({
    this.type = '',
    this.adId = '',
    this.swapRequestId = '',
    this.chatId = '',
    this.title = '',
    this.body = '',
  });

  final String type;
  final String adId;
  final String swapRequestId;
  final String chatId;
  final String title;
  final String body;

  PushDestination get destination {
    if (type == 'chat_message') return PushDestination.chat;
    if (type == 'smart_match') return PushDestination.matches;
    if (type == 'saved_search') return PushDestination.savedSearches;
    if (type.startsWith('swap_request')) {
      return PushDestination.swapRequests;
    }
    return PushDestination.notifications;
  }

  factory PushPayload.fromData(
    Map<String, dynamic> data, {
    String title = '',
    String body = '',
  }) {
    return PushPayload(
      type: data['type']?.toString() ?? '',
      adId: data['adId']?.toString() ?? '',
      swapRequestId: data['swapRequestId']?.toString() ?? '',
      chatId: data['chatId']?.toString() ?? '',
      title: title,
      body: body,
    );
  }

  Map<String, dynamic> toData() {
    return {
      'type': type,
      'adId': adId,
      'swapRequestId': swapRequestId,
      'chatId': chatId,
      'title': title,
      'body': body,
    };
  }

  /// Local-notification payload string (JSON round-trip).
  String encode() => jsonEncode(toData());

  static PushPayload? tryDecode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return PushPayload.fromData(
        decoded,
        title: decoded['title']?.toString() ?? '',
        body: decoded['body']?.toString() ?? '',
      );
    } catch (_) {
      return null;
    }
  }
}
