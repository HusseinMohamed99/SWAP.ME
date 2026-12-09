/// In-memory session state for the signed-in user.
///
/// Deliberately separate from `AppConstants` (which holds no mutable
/// state). Set at bootstrap from cache, updated on sign-in/sign-up,
/// cleared on logout. Consumers: SwapCubit (own ads, profile) and
/// the splash gate (routing decision).
abstract final class AppSession {
  static String? userId;

  static bool get isSignedIn => userId != null && userId!.isNotEmpty;

  static void clear() => userId = null;
}
