import 'package:swap_me/features/ads/data/model/ads_model.dart';

/// Phase E sharing + deep links for one ad.
///
/// Two link shapes, both carrying only the ad id:
/// - Share link (what the share sheet sends):
///   `https://husseinmohamed99.github.io/SWAP.ME/?ad=<adId>`
///   It opens the landing page, which shows a shared-ad banner with
///   an «open in the app» button. A verified https App Link is not
///   possible on github.io (we cannot host `/.well-known/
///   assetlinks.json` at the domain root), so the landing page is
///   the honest bridge — documented in the README.
/// - App link (what the landing button and any in-app entry use):
///   `baddilha://ad/<adId>` — Android intent filter + iOS URL
///   scheme, handled by Flutter's built-in deep linking (no extra
///   package): a cold start lands on the splash with the ad id
///   parked in [DeepLinkInbox], a warm start pushes the ad route.
///
/// [parseAdId] also accepts the landing URL itself and `#ad=<id>`
/// fragments, so a pasted/shared link in any of these shapes opens
/// the same ad. Anything else parses to null and the app shows its
/// honest not-found state instead of guessing.
abstract final class AdLink {
  static const String landingBase =
      'https://husseinmohamed99.github.io/SWAP.ME/';
  static const String appScheme = 'baddilha';

  /// Firestore ids are alphanumerics; keep the accepted shape tight
  /// so a crafted link can never smuggle a path or query into a
  /// document lookup.
  static final RegExp _adIdPattern = RegExp(r'^[A-Za-z0-9_-]{1,128}$');

  static bool isValidAdId(String? value) =>
      value != null && _adIdPattern.hasMatch(value.trim());

  static String landingUrl(String adId) =>
      '$landingBase?ad=${Uri.encodeComponent(adId.trim())}';

  static String appUrl(String adId) =>
      '$appScheme://ad/${Uri.encodeComponent(adId.trim())}';

  /// Extracts the ad id from any supported link shape, or null.
  static String? parseAdId(String? raw) {
    if (raw == null) return null;
    final text = raw.trim();
    if (text.isEmpty) return null;
    // A bare id is accepted as-is; callers only pass link/route
    // strings here, never plain in-app route names.
    if (isValidAdId(text)) return text;
    final uri = Uri.tryParse(text);
    if (uri == null) return null;
    // baddilha://ad/<id>
    if (uri.scheme == appScheme) {
      if (uri.host == 'ad' && uri.pathSegments.isNotEmpty) {
        final id = uri.pathSegments.first;
        return isValidAdId(id) ? id : null;
      }
      return null;
    }
    // Engine route names for a deep link arrive as the path (+query):
    // /ad/<id> or ad/<id>.
    final segments =
        uri.pathSegments.where((segment) => segment.isNotEmpty).toList();
    if (segments.length >= 2 && segments[segments.length - 2] == 'ad') {
      final id = segments.last;
      if (isValidAdId(id)) return id;
    }
    // Landing/share URL: ?ad=<id>
    final queryId = uri.queryParameters['ad'];
    if (isValidAdId(queryId)) return queryId!.trim();
    // Fragment form: #ad=<id>
    if (uri.fragment.isNotEmpty) {
      final fragmentParams = Uri.splitQueryString(uri.fragment);
      final fragmentId = fragmentParams['ad'];
      if (isValidAdId(fragmentId)) return fragmentId!.trim();
    }
    return null;
  }

  /// The share-sheet text for [ad] in the app's current language.
  /// Always ends with the landing share link; the wanted item is
  /// included only when the ad really states one.
  static String shareText(AdsModel ad, {required bool isArabic}) {
    final wants = ad.swapProductName.trim().isNotEmpty
        ? ad.swapProductName.trim()
        : ad.swapCategoryName.trim();
    final link = landingUrl(ad.adId);
    if (isArabic) {
      return [
        'شوف الإعلان ده على «بدّلها» للمقايضة:',
        '«${ad.name}»',
        if (wants.isNotEmpty) 'صاحبه عاوز يقايضه بـ: $wants',
        link,
      ].join('\n');
    }
    return [
      'Check out this swap ad on Baddilha (SWAP.ME):',
      '"${ad.name}"',
      if (wants.isNotEmpty) 'Its owner wants to swap it for: $wants',
      link,
    ].join('\n');
  }

  static String shareSubject(AdsModel ad, {required bool isArabic}) =>
      isArabic ? 'إعلان مقايضة: ${ad.name}' : 'Swap ad: ${ad.name}';
}

/// Parks a cold-start deep-link ad id until the shell (LayoutView)
/// is on screen and can push the ad. Set from `main` from the
/// platform's initial route; consumed exactly once.
abstract final class DeepLinkInbox {
  static String? pendingAdId;

  static String? consume() {
    final id = pendingAdId;
    pendingAdId = null;
    return id;
  }
}
