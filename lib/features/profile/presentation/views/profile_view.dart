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
import 'package:swap_me/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';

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
          showAppToast(
            text: l10n.profileSaved,
            state: AppToastState.success,
          );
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
                              style: context.textStyles.caption
                                  .copyWith(color: context.colors.muted),
                            ),
                            if (user.phone.isNotEmpty)
                              Text(
                                user.phone,
                                style: context.textStyles.caption
                                    .copyWith(color: context.colors.muted),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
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

  void _logOut(BuildContext context) {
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
