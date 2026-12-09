import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/helpers/formatters/app_date_formatter.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/loaders/app_shimmer_list.dart';
import 'package:swap_me/core/widgets/states/app_state_view.dart';
import 'package:swap_me/features/notifications/data/model/notification_model.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/features/chat/presentation/views/chat_view.dart';
import 'package:swap_me/features/matching/presentation/views/matches_view.dart';
import 'package:swap_me/features/ads/presentation/views/saved_searches_view.dart';
import 'package:swap_me/features/swap_requests/presentation/views/swap_requests_view.dart';

/// Notifications tab: real in-app notifications from
/// `users/{uid}/notifications`, newest first, with read state.
/// Tapping one marks it read; "mark all read" clears the badge.
class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});
  static const String routeName = AppPaths.notifications;

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  @override
  void initState() {
    super.initState();
    SwapCubit.get(context).getNotificationsData();
    SwapCubit.get(context).getSwapRequestsData();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<SwapCubit, SwapStates>(
      builder: (context, state) {
        final cubit = SwapCubit.get(context);
        if (cubit.notificationsLoading && cubit.notifications.isEmpty) {
          return const AppShimmerList();
        }
        if (cubit.notificationsError != null && cubit.notifications.isEmpty) {
          return AppErrorView(onRetry: cubit.getNotificationsData);
        }
        if (cubit.notifications.isEmpty) {
          return AppEmptyView(
            iconPath: AppAssets.iconBell,
            title: l10n.noNotificationsYet,
            body: l10n.noNotificationsBody,
          );
        }
        return Column(
          children: [
            if (cubit.unreadNotificationsCount > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${cubit.unreadNotificationsCount} ${l10n.unreadNotifications}',
                        style: context.textStyles.title,
                      ),
                    ),
                    AppButton.text(
                      label: l10n.markAllRead,
                      onPressed: cubit.markAllNotificationsRead,
                    ),
                  ],
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: cubit.getNotificationsData,
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: cubit.notifications.length,
                  separatorBuilder: (_, __) => Gaps.h12,
                  itemBuilder: (context, index) => _NotificationTile(
                    item: cubit.notifications[index],
                    onTap: () {
                      final item = cubit.notifications[index];
                      cubit.markNotificationRead(item);
                      // Phase D: match / saved-search alerts open
                      // their screens; request alerts open requests.
                      if (item.type == 'smart_match') {
                        Navigator.pushNamed(context, MatchesView.routeName);
                        return;
                      }
                      if (item.type == 'saved_search') {
                        Navigator.pushNamed(
                          context,
                          SavedSearchesView.routeName,
                        );
                        return;
                      }
                      if (item.type.startsWith('swap_request')) {
                        Navigator.pushNamed(
                          context,
                          SwapRequestsView.routeName,
                        );
                        return;
                      }
                      // Chat/completion/rating notices open the swap
                      // conversation when the request is loaded.
                      for (final request in [
                        ...cubit.incomingSwapRequests,
                        ...cubit.outgoingSwapRequests,
                      ]) {
                        if (request.id == item.swapRequestId &&
                            (request.isAccepted || request.isCompleted)) {
                          Navigator.pushNamed(
                            context,
                            ChatView.routeName,
                            arguments: request,
                          );
                          break;
                        }
                      }
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});

  final NotificationModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final created = DateTime.tryParse(item.createdAt);
    return Card(
      clipBehavior: Clip.antiAlias,
      color: item.isRead ? colors.surface : colors.background,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.border),
                ),
                child: Center(
                  child: AppIcon(
                    item.type == 'chat_message'
                        ? AppAssets.iconChat
                        : item.type == 'smart_match'
                            ? AppAssets.iconMatch
                            : item.type == 'saved_search'
                                ? AppAssets.iconBookmark
                                : item.type == 'swap_rated'
                                    ? AppAssets.iconStar
                                    : item.type.startsWith('swap_')
                                        ? AppAssets.iconSwap
                                        : AppAssets.iconBell,
                    color: item.isRead ? colors.muted : colors.accent,
                  ),
                ),
              ),
              Gaps.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: context.textStyles.title.copyWith(
                        fontWeight:
                            item.isRead ? FontWeight.normal : FontWeight.bold,
                      ),
                    ),
                    if (item.body.isNotEmpty) ...[
                      Gaps.h4,
                      Text(
                        item.body,
                        style: context.textStyles.body
                            .copyWith(color: colors.muted),
                      ),
                    ],
                    if (created != null) ...[
                      Gaps.h4,
                      Text(
                        AppDateFormatter.daysBetween(
                          created,
                          languageCode:
                              Localizations.localeOf(context).languageCode,
                        ),
                        style: context.textStyles.caption
                            .copyWith(color: colors.muted),
                      ),
                    ],
                  ],
                ),
              ),
              if (!item.isRead)
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    color: colors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
