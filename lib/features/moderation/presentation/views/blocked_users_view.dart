import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/core/widgets/loaders/app_shimmer_list.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/core/widgets/states/app_state_view.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';

/// Blocked users (`users/{myUid}/blocked`): who I blocked and a
/// one-tap unblock. Blocking hides their ads/requests from me and
/// stops swap requests between us (rules enforce the second part);
/// it does not hide my public ads from them — said plainly here.
class BlockedUsersView extends StatefulWidget {
  const BlockedUsersView({super.key});
  static const String routeName = AppPaths.blockedUsers;

  @override
  State<BlockedUsersView> createState() => _BlockedUsersViewState();
}

class _BlockedUsersViewState extends State<BlockedUsersView> {
  @override
  void initState() {
    super.initState();
    SwapCubit.get(context).getBlockedData();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(l10n.blockedUsers, style: context.textStyles.title),
      ),
      body: BlocBuilder<SwapCubit, SwapStates>(
        builder: (context, state) {
          final cubit = SwapCubit.get(context);
          if (cubit.blockedLoading && cubit.blockedUsers.isEmpty) {
            return const AppShimmerList();
          }
          if (cubit.blockedError != null && cubit.blockedUsers.isEmpty) {
            return AppErrorView(onRetry: cubit.getBlockedData);
          }
          if (cubit.blockedUsers.isEmpty) {
            return AppEmptyView(
              iconPath: AppAssets.iconBan,
              title: l10n.noBlockedUsers,
              body: l10n.noBlockedUsersBody,
            );
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                l10n.blockedNote,
                style: context.textStyles.body
                    .copyWith(color: context.colors.muted),
              ),
              Gaps.h16,
              for (final user in cubit.blockedUsers) ...[
                Card(
                  child: ListTile(
                    leading: ClipOval(
                      child: user.image.isNotEmpty
                          ? AppNetworkImage(
                              imageUrl: user.image,
                              width: 44,
                              height: 44,
                            )
                          : Container(
                              width: 44,
                              height: 44,
                              color:
                                  context.colors.accent.withValues(alpha: 0.14),
                              child: AppIcon(
                                AppAssets.iconBan,
                                color: context.colors.accent,
                              ),
                            ),
                    ),
                    title: Text(
                      user.name.trim().isEmpty
                          ? l10n.blockedUserFallback
                          : user.name.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      user.blockedAt.split('T').first,
                      style: context.textStyles.caption
                          .copyWith(color: context.colors.muted),
                    ),
                    trailing: AppButton.outlined(
                      label: l10n.unblockUser,
                      width: 110,
                      height: 40,
                      onPressed: () async {
                        final done = await cubit.unblockUser(user.uid);
                        if (!context.mounted) return;
                        showAppToast(
                          text: done
                              ? l10n.userUnblocked
                              : l10n.somethingWentWrong,
                          state: done
                              ? AppToastState.success
                              : AppToastState.error,
                        );
                      },
                    ),
                  ),
                ),
                Gaps.h12,
              ],
            ],
          );
        },
      ),
    );
  }
}
