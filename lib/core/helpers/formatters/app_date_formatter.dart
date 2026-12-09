/// Date helpers for ad timestamps.
///
/// Kept as pure functions so they are unit-testable without Firebase
/// or widgets.
abstract final class AppDateFormatter {
  /// Human "time ago" label in Arabic for an ad posted at [postDate]:
  /// minutes under an hour, hours under a day, then days.
  /// Consumed by: ads list and ad details.
  static String daysBetween(DateTime postDate, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final difference = reference.difference(postDate);
    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) return 'الآن';
        return '${difference.inMinutes} دقائق';
      }
      return '${difference.inHours} ساعات';
    }
    return '${difference.inDays} أيام';
  }
}
