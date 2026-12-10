import 'package:swap_me/features/ads/data/model/ads_model.dart';

/// How the ads list is ordered in search (phase: discovery).
enum AdsSort { newest, oldest, mostViewed, mostFavorited }

/// Arabic-aware search normalization, pure and unit-testable.
///
/// Arabic users type the same word many ways, so both the query and
/// the haystack pass through [normalize] before matching:
/// - diacritics (tashkeel U+064B..U+065F, U+0670) and tatweel
///   (U+0640) are removed,
/// - أ إ آ ٱ fold to ا, ة folds to ه, ى folds to ي,
/// - ؤ folds to و and ئ folds to ي,
/// - Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩) and Eastern Arabic-Indic
///   digits (۰۱۲۳۴۵۶۷۸۹) fold to ASCII digits,
/// - everything is lowercased and whitespace is collapsed.
abstract final class ArabicSearchNormalizer {
  static String normalize(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      // Tashkeel + superscript alef + tatweel: drop.
      if ((rune >= 0x064B && rune <= 0x065F) ||
          rune == 0x0670 ||
          rune == 0x0640) {
        continue;
      }
      // Arabic-Indic and Eastern Arabic-Indic digits -> ASCII.
      if (rune >= 0x0660 && rune <= 0x0669) {
        buffer.writeCharCode(0x30 + rune - 0x0660);
        continue;
      }
      if (rune >= 0x06F0 && rune <= 0x06F9) {
        buffer.writeCharCode(0x30 + rune - 0x06F0);
        continue;
      }
      buffer.writeCharCode(switch (rune) {
        0x0622 || 0x0623 || 0x0625 || 0x0671 => 0x0627, // آ أ إ ٱ -> ا
        0x0629 => 0x0647, // ة -> ه
        0x0649 => 0x064A, // ى -> ي
        0x0624 => 0x0648, // ؤ -> و
        0x0626 => 0x064A, // ئ -> ي
        _ => rune,
      });
    }
    return buffer
        .toString()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}

/// Ordering for ads lists. Ties keep the incoming order (Dart's
/// [List.sort] is not stable, so the original index breaks ties).
abstract final class AdsSorting {
  static List<AdsModel> sort(List<AdsModel> ads, AdsSort sort) {
    final indexed = ads.indexed.toList();
    DateTime dateOf(AdsModel ad) =>
        DateTime.tryParse(ad.dateTime) ??
        DateTime.fromMillisecondsSinceEpoch(0);
    int compare(AdsModel a, AdsModel b) => switch (sort) {
          AdsSort.newest => dateOf(b).compareTo(dateOf(a)),
          AdsSort.oldest => dateOf(a).compareTo(dateOf(b)),
          AdsSort.mostViewed => b.viewsCount.compareTo(a.viewsCount),
          AdsSort.mostFavorited =>
            b.favoritesCount.compareTo(a.favoritesCount),
        };
    indexed.sort((a, b) {
      final byKey = compare(a.$2, b.$2);
      return byKey != 0 ? byKey : a.$1.compareTo(b.$1);
    });
    return [for (final entry in indexed) entry.$2];
  }
}

/// Local recent-search history: newest first, de-duplicated under
/// [ArabicSearchNormalizer] (so "هاتف" and "هَاتِف" are one entry),
/// capped at [maxEntries]. Pure list logic; persistence lives in
/// the cubit via `CachingHelper`.
abstract final class SearchHistoryLogic {
  static const int maxEntries = 10;

  static List<String> add(List<String> history, String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return List.of(history);
    final key = ArabicSearchNormalizer.normalize(trimmed);
    return [
      trimmed,
      for (final entry in history)
        if (ArabicSearchNormalizer.normalize(entry) != key) entry,
    ].take(maxEntries).toList();
  }
}

/// Local recently-viewed ad ids: newest first, de-duplicated,
/// capped at [maxEntries]. Pure list logic.
abstract final class RecentlyViewedLogic {
  static const int maxEntries = 20;

  static List<String> add(List<String> ids, String adId) {
    final trimmed = adId.trim();
    if (trimmed.isEmpty) return List.of(ids);
    return [
      trimmed,
      for (final id in ids)
        if (id != trimmed) id,
    ].take(maxEntries).toList();
  }

  /// The ads for [ids] in most-recently-viewed order, skipping ids
  /// that are not among the loaded [ads] (deleted/hidden/not yet
  /// loaded ads simply do not appear).
  static List<AdsModel> resolve(List<String> ids, List<AdsModel> ads) {
    final byId = {for (final ad in ads) ad.adId: ad};
    return [
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ];
  }
}
