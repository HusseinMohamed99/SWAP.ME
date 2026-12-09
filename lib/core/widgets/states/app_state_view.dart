import 'package:flutter/material.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';

/// Honest empty state: custom flat icon, a title and an explanation.
class AppEmptyView extends StatelessWidget {
  const AppEmptyView({
    super.key,
    required this.iconPath,
    required this.title,
    this.body,
  });

  final String iconPath;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(iconPath, size: 88, color: context.colors.secondary),
            Gaps.h20,
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.textStyles.title,
            ),
            if (body != null) ...[
              Gaps.h8,
              Text(
                body!,
                textAlign: TextAlign.center,
                style: context.textStyles.body
                    .copyWith(color: context.colors.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Honest error state with a retry action. Never shows raw errors.
class AppErrorView extends StatelessWidget {
  const AppErrorView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(
              AppAssets.iconBell,
              size: 88,
              color: context.colors.error,
            ),
            Gaps.h20,
            Text(
              context.l10n.somethingWentWrong,
              textAlign: TextAlign.center,
              style: context.textStyles.title,
            ),
            Gaps.h16,
            AppButton.primary(
              label: context.l10n.retry,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
