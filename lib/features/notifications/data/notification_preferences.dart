/// Phase D notification settings: which kinds of alerts the user
/// wants, stored on their profile document as
/// `users/{uid}.notificationPreferences`.
///
/// The UI switches write this map, the foreground push display and
/// the in-app match/saved-search alert generation respect it, and a
/// future server sender must respect it too before sending a push
/// (see README: sending is not implemented client-side, on purpose).
enum NotificationCategory { requests, messages, matches }

class NotificationPreferences {
  const NotificationPreferences({
    this.requests = true,
    this.messages = true,
    this.matches = true,
  });

  /// Swap requests and their accept/reject/cancel outcomes.
  final bool requests;

  /// Chat messages.
  final bool messages;

  /// Smart matches and saved-search hits.
  final bool matches;

  bool isEnabled(NotificationCategory category) => switch (category) {
        NotificationCategory.requests => requests,
        NotificationCategory.messages => messages,
        NotificationCategory.matches => matches,
      };

  /// Whether an alert of [type] may be shown/generated. Unknown
  /// types (system notices, ratings) are always allowed so a new
  /// event kind is never silently swallowed.
  bool allowsType(String type) {
    final category = categoryForType(type);
    return category == null || isEnabled(category);
  }

  static NotificationCategory? categoryForType(String type) {
    if (type == 'chat_message') return NotificationCategory.messages;
    if (type == 'smart_match' || type == 'saved_search') {
      return NotificationCategory.matches;
    }
    if (type.startsWith('swap_request')) {
      return NotificationCategory.requests;
    }
    return null;
  }

  NotificationPreferences copyWith({
    bool? requests,
    bool? messages,
    bool? matches,
  }) {
    return NotificationPreferences(
      requests: requests ?? this.requests,
      messages: messages ?? this.messages,
      matches: matches ?? this.matches,
    );
  }

  NotificationPreferences withCategory(
    NotificationCategory category,
    bool value,
  ) {
    return switch (category) {
      NotificationCategory.requests => copyWith(requests: value),
      NotificationCategory.messages => copyWith(messages: value),
      NotificationCategory.matches => copyWith(matches: value),
    };
  }

  factory NotificationPreferences.fromFireStore(Object? data) {
    if (data is! Map) return const NotificationPreferences();
    return NotificationPreferences(
      requests: data['requests'] != false,
      messages: data['messages'] != false,
      matches: data['matches'] != false,
    );
  }

  Map<String, dynamic> toFireStore() {
    return {
      'requests': requests,
      'messages': messages,
      'matches': matches,
    };
  }
}
