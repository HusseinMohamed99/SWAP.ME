import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/core/widgets/images/app_logo.dart';

/// Profile tab: current user summary plus language/theme settings.
/// (Full profile editing is a later phase; this is its designed shell
/// with the existing data and the preference toggles.)
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});
  static const String routeName = AppPaths.profile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<SwapCubit, SwapStates>(
      builder: (context, state) {
        final user = SwapCubit.get(context).userModel;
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
                    ClipOval(
                      child: user != null && user.image.isNotEmpty
                          ? AppNetworkImage(
                              imageUrl: user.image,
                              width: 72,
                              height: 72,
                            )
                          : const AppLogo(size: 72, radius: 36),
                    ),
                    Gaps.w16,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: context.textStyles.title),
                          if (user != null)
                            Text(
                              user.email,
                              style: context.textStyles.caption
                                  .copyWith(color: context.colors.muted),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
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
        navigateAndFinish(context, routeName: OnboardingView.routeName);
        FirebaseAuth.instance.signOut();
        SwapCubit.get(context).changeBottomNav(0);
      }
    });
  }
}
