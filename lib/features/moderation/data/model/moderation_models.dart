import 'package:swap_me/features/ads/data/ad_lifecycle.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';

/// Phase C moderation: reports, blocking, spam limits, admin access
/// and ad visibility. Pure logic + Firestore shapes, kept out of the
/// cubit so every rule here is unit-testable without Firebase.
///
/// Honest limits (also documented in `firestore.rules`):
/// - Blocking is primarily client-side: it hides the blocked user's
///   ads/requests from *my* lists. The rules additionally refuse a
///   new swap request (and a stranger notification) between two users
///   when either side blocked the other, because rules can `exists()`
///   the other user's `blocked` subcollection even though clients
///   cannot read it. A blocked user can still see my public ads.
/// - A `hidden` ad is filtered out of every public list/search in
///   the client. Firestore list queries fail wholesale if any result
///   document is unreadable, so ads stay signed-in-readable and a
///   signed-in user who already knows a hidden ad's id could still
///   read that one document directly; it never appears in any list.
/// - Spam limits are enforced in the client before publishing.
///   Firestore rules cannot count documents, so the numeric caps
///   cannot be expressed in rules alone; rules instead validate ad
///   field shapes/lengths and pin new ads to `available`.

/// The single admin account. The client shows the admin panel only
/// for this email, and `firestore.rules` independently require the
/// same email in `request.auth.token.email` for every admin write
/// and for reading reports — the client check is never the security
/// boundary.
abstract final class AdminAccess {
  static const String adminEmail = 'hussein.mohamed.software@gmail.com';

  static bool isAdminEmail(String? email) =>
      email != null && email.trim().toLowerCase() == adminEmail;
}

/// Report reasons offered in the report sheet (stored ids).
abstract final class ReportReasons {
  static const String spam = 'spam';
  static const String fraud = 'fraud';
  static const String inappropriate = 'inappropriate';
  static const String wrongInfo = 'wrong_info';
  static const String harassment = 'harassment';
  static const String other = 'other';

  static const List<String> all = [
    spam,
    fraud,
    inappropriate,
    wrongInfo,
    harassment,
    other,
  ];

  static bool isValid(String reason) => all.contains(reason);
}

/// What a report points at.
abstract final class ReportTargetType {
  static const String ad = 'ad';
  static const String user = 'user';
}

/// Report lifecycle: `open` until the admin marks it `reviewed`
/// (acted on) or `dismissed` (no violation). Only the admin moves it.
abstract final class ReportStatus {
  static const String open = 'open';
  static const String reviewed = 'reviewed';
  static const String dismissed = 'dismissed';
}

/// One report in the top-level `reports` collection.
///
/// The document id is deterministic —
/// `{reporterId}_{targetType}_{targetId}` — and the rules make
/// reports create-once for the reporter, so one user can report the
/// same ad/user at most once, ever. Reports are readable only by
/// the admin (not even by their reporter), so the client cannot
/// pre-check existence; a second attempt is refused by the rules
/// and surfaced honestly as "already reported or not allowed".
class ReportModel {
  final String id;
  final String reporterId;

  /// [ReportTargetType.ad] or [ReportTargetType.user].
  final String targetType;

  /// Ad document id, or the reported user's uid.
  final String targetId;

  /// Owner of the reported ad, or the reported user themselves.
  final String targetOwnerId;

  /// Snapshot label for the admin list (ad name / user name), so the
  /// report stays readable even if the ad is later deleted.
  final String targetTitle;
  final String reason;
  final String details;
  final String status;
  final String createdAt;
  final String reviewedAt;
  final String reviewedBy;

  const ReportModel({
    required this.id,
    required this.reporterId,
    required this.targetType,
    required this.targetId,
    required this.targetOwnerId,
    this.targetTitle = '',
    required this.reason,
    this.details = '',
    this.status = ReportStatus.open,
    required this.createdAt,
    this.reviewedAt = '',
    this.reviewedBy = '',
  });

  static String documentId({
    required String reporterId,
    required String targetType,
    required String targetId,
  }) =>
      '${reporterId}_${targetType}_$targetId';

  bool get isAdReport => targetType == ReportTargetType.ad;
  bool get isOpen => status == ReportStatus.open;

  ReportModel copyWith({String? status, String? reviewedAt}) {
    return ReportModel(
      id: id,
      reporterId: reporterId,
      targetType: targetType,
      targetId: targetId,
      targetOwnerId: targetOwnerId,
      targetTitle: targetTitle,
      reason: reason,
      details: details,
      status: status ?? this.status,
      createdAt: createdAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewedBy: reviewedBy,
    );
  }

  factory ReportModel.fromFireStore(String id, Map<String, dynamic> data) {
    return ReportModel(
      id: id,
      reporterId: data['reporterId']?.toString() ?? '',
      targetType: data['targetType']?.toString() ?? '',
      targetId: data['targetId']?.toString() ?? '',
      targetOwnerId: data['targetOwnerId']?.toString() ?? '',
      targetTitle: data['targetTitle']?.toString() ?? '',
      reason: data['reason']?.toString() ?? '',
      details: data['details']?.toString() ?? '',
      status: data['status']?.toString() ?? ReportStatus.open,
      createdAt: data['createdAt']?.toString() ?? '',
      reviewedAt: data['reviewedAt']?.toString() ?? '',
      reviewedBy: data['reviewedBy']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toFireStore() {
    return {
      'reporterId': reporterId,
      'targetType': targetType,
      'targetId': targetId,
      'targetOwnerId': targetOwnerId,
      'targetTitle': targetTitle,
      'reason': reason,
      'details': details.trim(),
      'status': status,
      'createdAt': createdAt,
    };
  }
}

/// Outcome of a report submission, so the UI can confirm honestly
/// instead of pretending every tap sent a fresh report.
enum ReportSubmitResult { sent, alreadyReportedOrDenied, failed }

/// One blocked user, stored at `users/{myUid}/blocked/{theirUid}`
/// (owner-only in the rules). Name/image are snapshots for the
/// blocked list; the uid is the document id.
class BlockedUserModel {
  final String uid;
  final String name;
  final String image;
  final String blockedAt;

  const BlockedUserModel({
    required this.uid,
    this.name = '',
    this.image = '',
    required this.blockedAt,
  });

  factory BlockedUserModel.fromFireStore(
    String uid,
    Map<String, dynamic> data,
  ) {
    return BlockedUserModel(
      uid: uid,
      name: data['name']?.toString() ?? '',
      image: data['image']?.toString() ?? '',
      blockedAt: data['blockedAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toFireStore() {
    return {'name': name, 'image': image, 'blockedAt': blockedAt};
  }
}

/// Why publishing is currently refused by the spam limits.
enum SpamLimitResult { ok, activeLimitReached, dailyLimitReached }

/// Client-side anti-spam caps for publishing ads. Checked against a
/// fresh read of my own ads right before the photos upload, so a
/// refused publish never uploads anything.
abstract final class SpamLimits {
  /// At most this many not-yet-swapped ads at once.
  static const int maxActiveAds = 20;

  /// At most this many ads published per local calendar day.
  static const int maxAdsPerDay = 5;

  /// Active = still on the market (`available`) or hidden by the
  /// admin; a swapped ad no longer counts against the cap.
  static int activeCount(List<AdsModel> myAds) =>
      myAds.where((ad) => !ad.isSwapped).length;

  /// Ads whose stored `dateTime` falls on [now]'s local calendar
  /// day. Legacy/unparseable dates never count (never invented).
  static int publishedOn(List<AdsModel> myAds, DateTime now) {
    return myAds.where((ad) {
      final parsed = DateTime.tryParse(ad.dateTime);
      if (parsed == null) return false;
      final local = parsed.toLocal();
      return local.year == now.year &&
          local.month == now.month &&
          local.day == now.day;
    }).length;
  }

  static SpamLimitResult evaluate(List<AdsModel> myAds, DateTime now) {
    if (activeCount(myAds) >= maxActiveAds) {
      return SpamLimitResult.activeLimitReached;
    }
    if (publishedOn(myAds, now) >= maxAdsPerDay) {
      return SpamLimitResult.dailyLimitReached;
    }
    return SpamLimitResult.ok;
  }
}

/// Whether [ad] may appear in public lists/search for this viewer.
///
/// - My own ads always show to me (including a hidden one, so I can
///   see the admin hid it and delete/edit it).
/// - The admin sees everything (the panel needs hidden ads to
///   unhide them).
/// - A hidden ad never shows to anyone else.
/// - An expired ad never shows to anyone else (the owner still
///   sees it in My Ads, with a renew action).
/// - An ad whose owner I blocked never shows to me.
abstract final class AdVisibility {
  static bool isVisibleTo(
    AdsModel ad, {
    required String? viewerId,
    required Set<String> blockedIds,
    required bool viewerIsAdmin,
    DateTime? now,
  }) {
    if (viewerId != null && viewerId.isNotEmpty && ad.iD == viewerId) {
      return true;
    }
    if (viewerIsAdmin) return true;
    if (ad.isHidden) return false;
    if (AdExpiry.isExpired(ad, now ?? DateTime.now())) return false;
    if (blockedIds.contains(ad.iD)) return false;
    return true;
  }

  static List<AdsModel> visibleAds(
    List<AdsModel> ads, {
    required String? viewerId,
    required Set<String> blockedIds,
    required bool viewerIsAdmin,
    DateTime? now,
  }) {
    return ads
        .where(
          (ad) => isVisibleTo(
            ad,
            viewerId: viewerId,
            blockedIds: blockedIds,
            viewerIsAdmin: viewerIsAdmin,
            now: now,
          ),
        )
        .toList();
  }
}
