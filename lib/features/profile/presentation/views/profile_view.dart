import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/core/auth/app_session.dart';
import 'package:swap_me/core/caching/caching_helper.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/helpers/constants/app_constants.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/preferences/app_preferences_cubit.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/routing/app_router.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/images/app_logo.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/core/widgets/inputs/app_text_field.dart';
import 'package:swap_me/core/widgets/loaders/app_shimmer_list.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/core/widgets/states/app_state_view.dart';
import 'package:swap_me/features/ads/presentation/views/favorites_view.dart';
import 'package:swap_me/features/swap_requests/presentation/views/swap_requests_view.dart';
import 'package:swap_me/features/chat/presentation/views/chats_view.dart';
import 'package:swap_me/features/moderation/presentation/views/blocked_users_view.dart';
import 'package:swap_me/features/admin/presentation/views/admin_view.dart';
import 'package:swap_me/features/matching/presentation/views/matches_view.dart';
import 'package:swap_me/features/ads/presentation/views/saved_searches_view.dart';
import 'package:swap_me/features/notifications/data/notification_preferences.dart';
import 'package:swap_me/features/ratings/presentation/widgets/rate_swap_sheet.dart';
import 'package:swap_me/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/features/profile/data/account_deletion.dart';

/// Profile tab: the real signed-in profile from Firestore with
/// editable name/phone (saved back to `users/{uid}`), a favorites
/// entry, the language/theme settings and log out.
class ProfileView extends StatefulWidget {
  const ProfileView({super.key});
  static const String routeName = AppPaths.profile;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _prefilled = false;

  @override
  void initState() {
    super.initState();
    final cubit = SwapCubit.get(context);
    cubit.getChatsData();
    cubit.loadUserStats(AppSession.userId);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _prefill(SwapCubit cubit) {
    final user = cubit.userModel;
    if (_prefilled || user == null) return;
    _firstNameController.text = user.firstName;
    _lastNameController.text = user.lastName;
    _phoneController.text = user.phone;
    _prefilled = true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<SwapCubit, SwapStates>(
      listener: (context, state) {
        if (state is UpdateProfileSuccessState) {
          showAppToast(text: l10n.profileSaved, state: AppToastState.success);
        }
        if (state is UpdateProfileErrorState) {
          showAppToast(
            text: l10n.somethingWentWrong,
            state: AppToastState.error,
          );
        }
        if (state is UpdateProfileImageSuccessState) {
          showAppToast(
            text: l10n.profilePhotoUpdated,
            state: AppToastState.success,
          );
        }
        if (state is NotificationPreferencesChangedState) {
          showAppToast(
            text: l10n.notificationSettingsSaved,
            state: AppToastState.success,
          );
        }
        if (state is NotificationPreferencesErrorState) {
          showAppToast(
            text: l10n.notificationSettingsFailed,
            state: AppToastState.error,
          );
        }
        if (state is UpdateProfileImageErrorState) {
          showAppToast(
            text: l10n.photoUploadFailed,
            state: AppToastState.error,
          );
        }
      },
      builder: (context, state) {
        final cubit = SwapCubit.get(context);
        final user = cubit.userModel;
        _prefill(cubit);
        if (user == null && state is GetUserDataLoadingState) {
          return const AppShimmerList(itemCount: 3);
        }
        if (user == null && state is GetUserDataErrorState) {
          return AppErrorView(onRetry: cubit.getUserData);
        }
        final name = user == null
            ? l10n.profileGuest
            : '${user.firstName} ${user.lastName}'.trim();
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    InkWell(
                      onTap: user == null || cubit.profileImageUploading
                          ? null
                          : cubit.updateProfileImage,
                      customBorder: const CircleBorder(),
                      child: Stack(
                        children: [
                          ClipOval(
                            child: user != null && user.image.isNotEmpty
                                ? AppNetworkImage(
                                    imageUrl: user.image,
                                    width: 72,
                                    height: 72,
                                  )
                                : const AppLogo(size: 72, radius: 36),
                          ),
                          if (user != null)
                            PositionedDirectional(
                              end: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: context.colors.accent,
                                  shape: BoxShape.circle,
                                ),
                                child: cubit.profileImageUploading
                                    ? SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: context.colors.onPrimary,
                                        ),
                                      )
                                    : AppIcon(
                                        AppAssets.iconCamera,
                                        size: 14,
                                        color: context.colors.onPrimary,
                                      ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Gaps.w16,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: context.textStyles.title),
                          if (user != null) ...[
                            Text(
                              user.email,
                              style: context.textStyles.caption.copyWith(
                                color: context.colors.muted,
                              ),
                            ),
                            if (user.phone.isNotEmpty)
                              Text(
                                user.phone,
                                style: context.textStyles.caption.copyWith(
                                  color: context.colors.muted,
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (user != null) ...[Gaps.h20, _MyStatsCard(cubit: cubit)],
            if (user != null) ...[
              Gaps.h20,
              Text(l10n.editProfile, style: context.textStyles.title),
              Gaps.h12,
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        AppTextField(
                          controller: _firstNameController,
                          labelText: l10n.firstName,
                          suffixIconPath: AppAssets.iconPerson,
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                                  ? l10n.enterFirstName
                                  : null,
                        ),
                        Gaps.h12,
                        AppTextField(
                          controller: _lastNameController,
                          labelText: l10n.lastName,
                          suffixIconPath: AppAssets.iconPerson,
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                                  ? l10n.enterLastName
                                  : null,
                        ),
                        Gaps.h12,
                        AppTextField(
                          controller: _phoneController,
                          labelText: l10n.phone,
                          keyboardType: TextInputType.phone,
                          suffixIconPath: AppAssets.iconPhone,
                          validator: (value) {
                            final phone = value?.trim() ?? '';
                            if (phone.isEmpty) return l10n.enterPhone;
                            if (phone.length != 11) return l10n.phoneMustBe11;
                            return null;
                          },
                        ),
                        Gaps.h16,
                        AppButton.primary(
                          label: l10n.saveChanges,
                          iconPath: AppAssets.iconCheck,
                          isLoading: cubit.profileSaving,
                          onPressed: () {
                            if (_formKey.currentState?.validate() ?? false) {
                              cubit.updateProfile(
                                firstName: _firstNameController.text,
                                lastName: _lastNameController.text,
                                phone: _phoneController.text,
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            Gaps.h20,
            Card(
              child: ListTile(
                leading: AppIcon(
                  AppAssets.iconHeart,
                  color: context.colors.accent,
                ),
                title: Text(l10n.favorites),
                trailing: AppIcon(
                  AppAssets.iconChevronDown,
                  color: context.colors.muted,
                ),
                onTap: () =>
                    Navigator.pushNamed(context, FavoritesView.routeName),
              ),
            ),
            Gaps.h12,
            Card(
              child: ListTile(
                leading: AppIcon(
                  AppAssets.iconSwap,
                  color: context.colors.accent,
                ),
                title: Text(l10n.swapRequests),
                trailing: AppIcon(
                  AppAssets.iconChevronDown,
                  color: context.colors.muted,
                ),
                onTap: () =>
                    Navigator.pushNamed(context, SwapRequestsView.routeName),
              ),
            ),
            Gaps.h12,
            Card(
              child: ListTile(
                leading: AppIcon(
                  AppAssets.iconChat,
                  color: context.colors.accent,
                ),
                title: Text(l10n.chats),
                trailing: cubit.unreadChatsCount > 0
                    ? Badge(
                        label: Text('${cubit.unreadChatsCount}'),
                        child: AppIcon(
                          AppAssets.iconChevronDown,
                          color: context.colors.muted,
                        ),
                      )
                    : AppIcon(
                        AppAssets.iconChevronDown,
                        color: context.colors.muted,
                      ),
                onTap: () => Navigator.pushNamed(context, ChatsView.routeName),
              ),
            ),
            Gaps.h12,
            Card(
              child: ListTile(
                leading: AppIcon(
                  AppAssets.iconBan,
                  color: context.colors.accent,
                ),
                title: Text(l10n.blockedUsers),
                trailing: cubit.blockedUsers.isNotEmpty
                    ? Badge(
                        label: Text('${cubit.blockedUsers.length}'),
                        child: AppIcon(
                          AppAssets.iconChevronDown,
                          color: context.colors.muted,
                        ),
                      )
                    : AppIcon(
                        AppAssets.iconChevronDown,
                        color: context.colors.muted,
                      ),
                onTap: () =>
                    Navigator.pushNamed(context, BlockedUsersView.routeName),
              ),
            ),
            // Phase C: the admin panel entry exists only for the
            // admin account (rules enforce the same email server-side).
            if (cubit.isAdmin) ...[
              Gaps.h12,
              Card(
                child: ListTile(
                  leading: AppIcon(
                    AppAssets.iconShield,
                    color: context.colors.accent,
                  ),
                  title: Text(l10n.adminPanel),
                  trailing: AppIcon(
                    AppAssets.iconChevronDown,
                    color: context.colors.muted,
                  ),
                  onTap: () =>
                      Navigator.pushNamed(context, AdminView.routeName),
                ),
              ),
            ],
            Gaps.h12,
            Card(
              child: ListTile(
                leading: AppIcon(
                  AppAssets.iconMatch,
                  color: context.colors.accent,
                ),
                title: Text(l10n.matchesForYou),
                trailing: (cubit.smartMatches.isNotEmpty ||
                        cubit.tripleChainProposals.isNotEmpty)
                    ? Badge(
                        label: Text(
                          '${cubit.smartMatches.length + cubit.tripleChainProposals.length}',
                        ),
                        child: AppIcon(
                          AppAssets.iconChevronDown,
                          color: context.colors.muted,
                        ),
                      )
                    : AppIcon(
                        AppAssets.iconChevronDown,
                        color: context.colors.muted,
                      ),
                onTap: () =>
                    Navigator.pushNamed(context, MatchesView.routeName),
              ),
            ),
            Gaps.h12,
            Card(
              child: ListTile(
                leading: AppIcon(
                  AppAssets.iconBookmark,
                  color: context.colors.accent,
                ),
                title: Text(l10n.savedSearches),
                trailing: cubit.savedSearches.isNotEmpty
                    ? Badge(
                        label: Text('${cubit.savedSearches.length}'),
                        child: AppIcon(
                          AppAssets.iconChevronDown,
                          color: context.colors.muted,
                        ),
                      )
                    : AppIcon(
                        AppAssets.iconChevronDown,
                        color: context.colors.muted,
                      ),
                onTap: () =>
                    Navigator.pushNamed(context, SavedSearchesView.routeName),
              ),
            ),
            if (user != null) ...[
              Gaps.h20,
              Text(l10n.notificationSettings, style: context.textStyles.title),
              Gaps.h12,
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: AppIcon(AppAssets.iconSwap),
                      title: Text(l10n.notifyRequests),
                      subtitle: Text(l10n.notifyRequestsBody),
                      value: cubit.notificationPreferences.requests,
                      onChanged: (value) => cubit.updateNotificationPreference(
                        NotificationCategory.requests,
                        value,
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: AppIcon(AppAssets.iconChat),
                      title: Text(l10n.notifyMessages),
                      subtitle: Text(l10n.notifyMessagesBody),
                      value: cubit.notificationPreferences.messages,
                      onChanged: (value) => cubit.updateNotificationPreference(
                        NotificationCategory.messages,
                        value,
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: AppIcon(AppAssets.iconMatch),
                      title: Text(l10n.notifyMatches),
                      subtitle: Text(l10n.notifyMatchesBody),
                      value: cubit.notificationPreferences.matches,
                      onChanged: (value) => cubit.updateNotificationPreference(
                        NotificationCategory.matches,
                        value,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: AppIcon(
                        AppAssets.iconBell,
                        color: context.colors.muted,
                      ),
                      title: Text(
                        cubit.pushPermissionStatus == 'authorized' ||
                                cubit.pushPermissionStatus == 'provisional'
                            ? l10n.pushPermissionGranted
                            : l10n.pushPermissionDenied,
                        style: context.textStyles.body,
                      ),
                      subtitle: Text(l10n.pushPermissionNote),
                    ),
                  ],
                ),
              ),
            ],
            Gaps.h20,
            Text(l10n.settings, style: context.textStyles.title),
            Gaps.h12,
            BlocBuilder<AppPreferencesCubit, AppPreferencesState>(
              builder: (context, preferences) {
                final prefs = context.read<AppPreferencesCubit>();
                return Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: AppIcon(AppAssets.iconLanguage),
                        title: Text(l10n.language),
                        trailing: SegmentedButton<String>(
                          segments: [
                            ButtonSegment(
                              value: 'ar',
                              label: Text(l10n.arabic),
                            ),
                            ButtonSegment(
                              value: 'en',
                              label: Text(l10n.english),
                            ),
                          ],
                          selected: {preferences.locale.languageCode},
                          onSelectionChanged: (selection) =>
                              prefs.setLanguage(selection.first),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: AppIcon(
                          preferences.themeMode == ThemeMode.dark
                              ? AppAssets.iconMoon
                              : AppAssets.iconSun,
                        ),
                        title: Text(l10n.theme),
                        trailing: SegmentedButton<ThemeMode>(
                          segments: [
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text(l10n.lightTheme),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text(l10n.darkTheme),
                            ),
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text(l10n.systemTheme),
                            ),
                          ],
                          selected: {preferences.themeMode},
                          onSelectionChanged: (selection) =>
                              prefs.setThemeMode(selection.first),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            // Phase F: account deletion. Shown whenever a session
            // exists — even if the profile document is already gone
            // (a retry after a partial deletion) — so finishing the
            // deletion is always reachable.
            if (AppSession.isSignedIn) ...[
              Gaps.h12,
              Card(
                child: ListTile(
                  leading: AppIcon(
                    AppAssets.iconTrash,
                    color: context.colors.error,
                  ),
                  title: Text(
                    l10n.deleteAccount,
                    style: TextStyle(color: context.colors.error),
                  ),
                  subtitle: Text(l10n.deleteAccountSubtitle),
                  trailing: cubit.accountDeleting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : AppIcon(
                          AppAssets.iconChevronDown,
                          color: context.colors.muted,
                        ),
                  onTap: cubit.accountDeleting
                      ? null
                      : () => _confirmDeleteAccount(context),
                ),
              ),
            ],
            Gaps.h20,
            Card(
              child: ListTile(
                leading: AppIcon(
                  AppAssets.iconLogout,
                  color: context.colors.error,
                ),
                title: Text(
                  l10n.logout,
                  style: TextStyle(color: context.colors.error),
                ),
                onTap: () => _logOut(context),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Phase F account-deletion flow: an explicit confirmation that
  /// names what is deleted and what may honestly remain, then the
  /// deletion itself. A stale sign-in (or a surprise
  /// `requires-recent-login`) asks for the password and retries;
  /// a partial failure says so and offers a retry that resumes.
  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = SwapCubit.get(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: AppIcon(
          AppAssets.iconTrash,
          size: 36,
          color: dialogContext.colors.error,
        ),
        title: Text(l10n.deleteAccountTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.deleteAccountBody),
              Gaps.h12,
              Text(
                l10n.deleteAccountLimits,
                style: dialogContext.textStyles.body.copyWith(
                  color: dialogContext.colors.muted,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          AppButton.destructive(
            label: l10n.deleteAccountConfirm,
            iconPath: AppAssets.iconTrash,
            onPressed: () => Navigator.pop(dialogContext, true),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    String? password;
    // Ask up front when the sign-in is already stale, so the data
    // is not deleted before discovering the login cannot go yet.
    if (cubit.accountDeletionNeedsPassword) {
      password = await _askDeletionPassword(context);
      if (password == null || !context.mounted) return;
    }

    while (true) {
      if (!context.mounted) return;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              Gaps.w16,
              Expanded(child: Text(l10n.deletingAccount)),
            ],
          ),
        ),
      );
      final result = await cubit.deleteAccount(password: password);
      if (!context.mounted) return;
      Navigator.pop(context); // the progress dialog

      switch (result.status) {
        case AccountDeletionStatus.success:
          showAppToast(
            text: l10n.deleteAccountSuccess,
            state: AppToastState.success,
          );
          navigateAndFinish(context, routeName: OnboardingView.routeName);
          cubit.changeBottomNav(0);
          return;
        case AccountDeletionStatus.needsReauth:
          password = await _askDeletionPassword(context);
          if (password == null || !context.mounted) return;
        case AccountDeletionStatus.wrongPassword:
          showAppToast(
            text: l10n.deleteAccountWrongPassword,
            state: AppToastState.error,
          );
          password = await _askDeletionPassword(context);
          if (password == null || !context.mounted) return;
        case AccountDeletionStatus.partialFailure:
          final retry = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(l10n.deleteAccountTitle),
              content: Text(l10n.deleteAccountPartial),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(l10n.cancel),
                ),
                AppButton.destructive(
                  label: l10n.retry,
                  iconPath: AppAssets.iconTrash,
                  onPressed: () => Navigator.pop(dialogContext, true),
                ),
              ],
            ),
          );
          if (retry != true || !context.mounted) return;
        case AccountDeletionStatus.noSession:
          showAppToast(
            text: l10n.deleteAccountFailed,
            state: AppToastState.error,
          );
          return;
      }
    }
  }

  /// Password prompt for re-authentication. Returns null when the
  /// user backs out — nothing is deleted by backing out here.
  Future<String?> _askDeletionPassword(BuildContext context) async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final password = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: AppIcon(
          AppAssets.iconLock,
          size: 36,
          color: dialogContext.colors.accent,
        ),
        title: Text(l10n.deleteAccountPasswordTitle),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.deleteAccountPasswordBody),
              Gaps.h16,
              AppTextField(
                controller: controller,
                labelText: l10n.password,
                obscureText: true,
                suffixIconPath: AppAssets.iconLock,
                validator: (value) => (value == null || value.isEmpty)
                    ? l10n.enterPassword
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          AppButton.destructive(
            label: l10n.deleteAccountConfirm,
            iconPath: AppAssets.iconTrash,
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(dialogContext, controller.text);
              }
            },
          ),
        ],
      ),
    );
    controller.dispose();
    return password;
  }

  void _logOut(BuildContext context) {
    // Stop pushes to this device for the signed-out account first.
    SwapCubit.get(context).removeCurrentPushToken();
    CachingHelper.remove(AppConstants.userIdCacheKey).then((value) {
      if (value && context.mounted) {
        AppSession.clear();
        navigateAndFinish(context, routeName: OnboardingView.routeName);
        FirebaseAuth.instance.signOut();
        SwapCubit.get(context).changeBottomNav(0);
      }
    });
  }
}

/// My public swap stats: average stars, ratings count, successful
/// swaps, the successful-swap history and received ratings. All
/// computed from the public `ratings`/`completedSwaps` records;
/// honest shimmer/empty/error states, never invented numbers.
class _MyStatsCard extends StatelessWidget {
  const _MyStatsCard({required this.cubit});

  final SwapCubit cubit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final uid = AppSession.userId;
    final stats = cubit.myStats;
    if (stats == null) {
      if (uid != null && cubit.userStatsErrorIds.contains(uid)) {
        return AppErrorView(
          onRetry: () => cubit.loadUserStats(uid, force: true),
        );
      }
      return const AppShimmerList(itemCount: 2);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatValue(
                      iconPath: AppAssets.iconStarFilled,
                      value: stats.hasRatings ? stats.averageLabel : '—',
                      label: l10n.averageRating,
                    ),
                    _StatValue(
                      iconPath: AppAssets.iconStar,
                      value: '${stats.ratingsCount}',
                      label: l10n.ratingsCount,
                    ),
                    _StatValue(
                      iconPath: AppAssets.iconSwap,
                      value: '${stats.completedSwapsCount}',
                      label: l10n.successfulSwaps,
                    ),
                  ],
                ),
                if (!stats.hasRatings) ...[
                  Gaps.h12,
                  Text(
                    l10n.noRatingsYet,
                    style: context.textStyles.body.copyWith(
                      color: context.colors.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Gaps.h20,
        Text(l10n.successfulSwapsHistory, style: context.textStyles.title),
        Gaps.h12,
        if (stats.completedSwaps.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  AppIcon(
                    AppAssets.iconSwap,
                    size: 44,
                    color: context.colors.secondary,
                  ),
                  Gaps.h8,
                  Text(
                    l10n.noSuccessfulSwapsYet,
                    style: context.textStyles.title,
                  ),
                  Text(
                    l10n.noSuccessfulSwapsBody,
                    textAlign: TextAlign.center,
                    style: context.textStyles.body.copyWith(
                      color: context.colors.muted,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          for (final swap in stats.completedSwaps) ...[
            Card(
              child: ListTile(
                leading: AppIcon(
                  AppAssets.iconCheck,
                  color: context.colors.success,
                ),
                title: Text(
                  '${swap.senderAdName} ⇄ ${swap.receiverAdName}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  swap.completedAt.split('T').first,
                  style: context.textStyles.caption.copyWith(
                    color: context.colors.muted,
                  ),
                ),
              ),
            ),
            Gaps.h8,
          ],
        if (stats.ratings.isNotEmpty) ...[
          Gaps.h12,
          Text(l10n.receivedRatings, style: context.textStyles.title),
          Gaps.h12,
          for (final rating in stats.ratings) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StarRatingRow(stars: rating.stars.toDouble(), size: 20),
                        Gaps.w8,
                        Expanded(
                          child: Text(
                            rating.raterName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.body,
                          ),
                        ),
                      ],
                    ),
                    if (rating.comment.isNotEmpty) ...[
                      Gaps.h8,
                      Text(rating.comment, style: context.textStyles.body),
                    ],
                  ],
                ),
              ),
            ),
            Gaps.h8,
          ],
        ],
      ],
    );
  }
}

class _StatValue extends StatelessWidget {
  const _StatValue({
    required this.iconPath,
    required this.value,
    required this.label,
  });

  final String iconPath;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppIcon(iconPath, size: 28, color: context.colors.accent),
        Gaps.h4,
        Text(value, style: context.textStyles.headline),
        Text(
          label,
          style: context.textStyles.caption.copyWith(
            color: context.colors.muted,
          ),
        ),
      ],
    );
  }
}
