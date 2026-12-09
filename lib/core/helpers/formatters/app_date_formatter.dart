/// Date helpers for ad timestamps.
///
/// Kept as pure functions so they are unit-testable without Firebase
/// or widgets.
abstract final class AppDateFormatter {
  /// Human "time ago" label for an ad posted at [postDate], in
  /// [languageCode] (`ar` default, `en` supported): minutes under an
  /// hour, hours under a day, then days.
  /// Consumed by: ads list and ad details.
  static String daysBetween(
    DateTime postDate, {
    DateTime? now,
    String languageCode = 'ar',
  }) {
    final reference = now ?? DateTime.now();
    final difference = reference.difference(postDate);
    final en = languageCode == 'en';
    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) return en ? 'now' : 'الآن';
        return '${difference.inMinutes} ${en ? 'min' : 'دقائق'}';
      }
      return '${difference.inHours} ${en ? 'h' : 'ساعات'}';
    }
    return '${difference.inDays} ${en ? 'd' : 'أيام'}';
  }
}
