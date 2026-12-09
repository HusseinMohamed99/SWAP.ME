import 'package:flutter/material.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';

/// Notifications tab designed empty state.
/// (Real notifications are a later phase.)
class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});
  static const String routeName = AppPaths.notifications;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(
              AppAssets.iconBell,
              size: 88,
              color: context.colors.secondary,
            ),
            Gaps.h20,
            Text(l10n.noNotificationsYet, style: context.textStyles.title),
            Gaps.h8,
            Text(
              l10n.noNotificationsBody,
              textAlign: TextAlign.center,
              style:
                  context.textStyles.body.copyWith(color: context.colors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
