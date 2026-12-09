/// Pure account-deletion planning (phase F).
///
/// No Firebase, no Flutter: the cubit feeds this the signed-in uid
/// and the swap requests that mention it, and gets back an ordered,
/// testable plan. The deletion order is deliberate and safe:
///
/// 1. [AccountDeletionStage.requests] — pending swap requests are
///    cancelled (mine) / rejected (incoming) first, so nobody can
///    accept a request while the account is disappearing. A pending
///    triple-swap leg I only participate in is cancelled once its
///    sibling leg is broken (the rules allow exactly that).
/// 2. [AccountDeletionStage.ads] — my ads.
/// 3. [AccountDeletionStage.subcollections] — favorites, saved
///    searches, blocked list and notifications under `users/{uid}`
///    (Firestore never deletes subcollections with the parent).
/// 4. [AccountDeletionStage.profile] — the `users/{uid}` document
///    itself (profile, FCM tokens, notification preferences).
/// 5. [AccountDeletionStage.auth] — the Firebase Auth account,
///    last, because every step above needs the signed-in session.
///    If Auth demands a recent login here, the data is already
///    gone and only the login remains; re-authenticating and
///    retrying is safe because every earlier stage is idempotent
///    (it re-queries and finds nothing left).
///
/// Honest limits, stated in the UI/README/landing: accepted and
/// completed requests, chats and their messages, completed-swap
/// records and ratings are shared records with the other party and
/// stay as their history (the rules make them undeletable by
/// design); reports I filed stay for the admin; favorite snapshots
/// of my ads in other users' favorites stay in their lists; and
/// Cloudinary photos cannot be deleted by an unsigned client.
library;

/// The ordered stages of an account deletion. Auth is always last.
enum AccountDeletionStage { requests, ads, subcollections, profile, auth }

/// What the deletion does with one swap request.
enum RequestDeletionAction {
  /// Pending and sent by me: `pending -> cancelled`.
  cancelMine,

  /// Pending and sent to me: `pending -> rejected`.
  rejectIncoming,

  /// Pending triple-swap leg I participate in without being its
  /// sender or receiver, whose sibling leg is (or is about to be)
  /// rejected/cancelled: `pending -> cancelled`, which the rules
  /// allow any participant once the chain is broken. Runs after
  /// [cancelMine]/[rejectIncoming] so the sibling is really broken
  /// on the server before this write is attempted.
  cancelBrokenChainLeg,

  /// Left untouched: already terminal, or accepted/completed —
  /// a shared record that stays as the other party's history.
  keep,
}

/// The fields of a swap request the deletion plan needs.
class DeletionRequestInfo {
  const DeletionRequestInfo({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.status,
    this.chainId = '',
    this.chainSiblingRequestId = '',
    this.chainParticipantIds = const [],
  });

  final String id;
  final String senderId;
  final String receiverId;

  /// Raw status name: pending/accepted/rejected/cancelled/completed.
  final String status;
  final String chainId;
  final String chainSiblingRequestId;
  final List<String> chainParticipantIds;

  bool get isPending => status == 'pending';
  bool get isBroken => status == 'rejected' || status == 'cancelled';
}

/// One planned request write, in execution order.
class PlannedRequestAction {
  const PlannedRequestAction({
    required this.requestId,
    required this.action,
    required this.newStatus,
  });

  final String requestId;
  final RequestDeletionAction action;

  /// The status to write: `cancelled` or `rejected`.
  final String newStatus;
}

/// Plans the request stage for [uid] over every request that
/// mentions them (as sender, receiver or chain participant).
///
/// The returned list is ordered: my cancellations and incoming
/// rejections first, broken-chain-leg cancellations last, so the
/// caller can commit them in that order (batching each group).
/// Requests that stay as the other party's record are not in the
/// list at all — see [RequestDeletionAction.keep].
List<PlannedRequestAction> planRequestActions({
  required String uid,
  required List<DeletionRequestInfo> requests,
}) {
  final byId = {for (final request in requests) request.id: request};
  final first = <PlannedRequestAction>[];
  final chainLegs = <PlannedRequestAction>[];
  // Ids this plan itself breaks; a chain leg whose sibling is in
  // here becomes cancellable once the first group has committed.
  final brokenByPlan = <String>{};

  for (final request in requests) {
    if (!request.isPending) continue;
    if (request.senderId == uid) {
      first.add(
        PlannedRequestAction(
          requestId: request.id,
          action: RequestDeletionAction.cancelMine,
          newStatus: 'cancelled',
        ),
      );
      brokenByPlan.add(request.id);
    } else if (request.receiverId == uid) {
      first.add(
        PlannedRequestAction(
          requestId: request.id,
          action: RequestDeletionAction.rejectIncoming,
          newStatus: 'rejected',
        ),
      );
      brokenByPlan.add(request.id);
    }
  }

  for (final request in requests) {
    if (!request.isPending) continue;
    if (request.senderId == uid || request.receiverId == uid) continue;
    if (!request.chainParticipantIds.contains(uid)) continue;
    final sibling = byId[request.chainSiblingRequestId];
    final siblingBroken =
        brokenByPlan.contains(request.chainSiblingRequestId) ||
            (sibling?.isBroken ?? false);
    if (!siblingBroken) continue;
    chainLegs.add(
      PlannedRequestAction(
        requestId: request.id,
        action: RequestDeletionAction.cancelBrokenChainLeg,
        newStatus: 'cancelled',
      ),
    );
  }

  return [...first, ...chainLegs];
}

/// How old a sign-in may be before Firebase Auth is expected to
/// demand a recent login for account deletion. Firebase's own
/// window is about five minutes; asking for the password up front
/// when the sign-in is older than this avoids deleting all the
/// data first and only then discovering the login cannot go yet.
/// (The cubit still handles a surprise `requires-recent-login`.)
const Duration accountDeletionReauthWindow = Duration(minutes: 5);

/// True when deleting the Auth account will probably need the
/// password again: no recorded sign-in, or one older than
/// [accountDeletionReauthWindow] at [now].
bool accountDeletionNeedsReauth({
  required DateTime? lastSignInTime,
  required DateTime now,
}) {
  if (lastSignInTime == null) return true;
  return now.difference(lastSignInTime) > accountDeletionReauthWindow;
}

/// Splits [items] into Firestore-write batches. A batch accepts at
/// most 500 writes; 400 leaves headroom and keeps each commit
/// small enough to retry cheaply after a partial failure.
List<List<T>> deletionBatches<T>(List<T> items, {int size = 400}) {
  final batches = <List<T>>[];
  for (var start = 0; start < items.length; start += size) {
    final end = start + size > items.length ? items.length : start + size;
    batches.add(items.sublist(start, end));
  }
  return batches;
}

/// The outcome of one deletion attempt, for the profile UI.
enum AccountDeletionStatus {
  /// Data and Auth account are gone; the session is cleared.
  success,

  /// The data stages finished but Firebase Auth wants a recent
  /// login: ask for the password and retry (idempotent).
  needsReauth,

  /// The supplied password was rejected; nothing was deleted in
  /// this attempt (re-authentication runs before any data stage
  /// when a password is supplied).
  wrongPassword,

  /// A data/Auth stage failed partway. Whatever earlier stages
  /// committed stays deleted; retrying resumes safely.
  partialFailure,

  /// No signed-in account to delete.
  noSession,
}

/// Result of `SwapCubit.deleteAccount`.
class AccountDeletionResult {
  const AccountDeletionResult(this.status, {this.failedStage});

  final AccountDeletionStatus status;

  /// The stage that failed, for [AccountDeletionStatus.partialFailure].
  final AccountDeletionStage? failedStage;

  bool get isSuccess => status == AccountDeletionStatus.success;
}
