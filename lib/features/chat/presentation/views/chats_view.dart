import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/core/auth/app_session.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/helpers/formatters/app_date_formatter.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/core/widgets/loaders/app_shimmer_list.dart';
import 'package:swap_me/core/widgets/states/app_state_view.dart';
import 'package:swap_me/features/chat/data/model/chat_models.dart';
import 'package:swap_me/features/chat/presentation/views/chat_view.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/features/swap_requests/data/model/swap_request_model.dart';

/// Conversations list: one chat per accepted/completed swap,
/// last activity first, with per-chat unread counters. Honest
/// shimmer/empty/error states like the rest of the app.
class ChatsView extends StatefulWidget {
  const ChatsView({super.key});
  static const String routeName = AppPaths.chats;

  @override
  State<ChatsView> createState() => _ChatsViewState();
}

class _ChatsViewState extends State<ChatsView> {
  @override
  void initState() {
    super.initState();
    final cubit = SwapCubit.get(context);
    cubit.getChatsData();
    cubit.getSwapRequestsData();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(l10n.chats, style: context.textStyles.title),
      ),
      body: BlocBuilder<SwapCubit, SwapStates>(
        builder: (context, state) {
          final cubit = SwapCubit.get(context);
          if (cubit.chatsLoading && cubit.chats.isEmpty) {
            return const AppShimmerList();
          }
          if (cubit.chatsError != null && cubit.chats.isEmpty) {
            return AppErrorView(onRetry: cubit.getChatsData);
          }
          if (cubit.chats.isEmpty) {
            return AppEmptyView(
              iconPath: AppAssets.iconChat,
              title: l10n.noChatsYet,
              body: l10n.noChatsBody,
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              cubit.getChatsData();
              await cubit.getSwapRequestsData();
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: cubit.chats.length,
              separatorBuilder: (_, __) => Gaps.h12,
              itemBuilder: (context, index) =>
                  _ChatTile(chat: cubit.chats[index]),
            ),
          );
        },
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  const _ChatTile({required this.chat});

  final ChatModel chat;

  SwapRequestModel? _requestFor(SwapCubit cubit) {
    for (final request in [
      ...cubit.incomingSwapRequests,
      ...cubit.outgoingSwapRequests,
    ]) {
      if (request.id == chat.swapRequestId) return request;
    }
    return null;
  }

  String _preview(BuildContext context) {
    final l10n = context.l10n;
    return switch (chat.lastMessageType) {
      ChatMessageType.text => chat.lastMessageText,
      ChatMessageType.image => l10n.photoMessage,
      ChatMessageType.location => l10n.locationMessage,
      null => l10n.noMessagesBody,
    };
  }

  @override
  Widget build(BuildContext context) {
    final cubit = SwapCubit.get(context);
    final unread = chat.unreadFor(AppSession.userId);
    final lastAt = DateTime.tryParse(chat.sortKey);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          final request = _requestFor(cubit);
          if (request != null) {
            Navigator.pushNamed(
              context,
              ChatView.routeName,
              arguments: request,
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AppNetworkImage(
                  imageUrl: chat.senderAdImage,
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                ),
              ),
              Gaps.w8,
              AppIcon(
                AppAssets.iconSwap,
                size: 22,
                color: context.colors.accent,
              ),
              Gaps.w8,
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AppNetworkImage(
                  imageUrl: chat.receiverAdImage,
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                ),
              ),
              Gaps.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${chat.senderAdName} ⇄ ${chat.receiverAdName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.title.copyWith(
                        fontWeight:
                            unread > 0 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    Gaps.h4,
                    Text(
                      _preview(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.body.copyWith(
                        color: unread > 0
                            ? context.colors.onSurface
                            : context.colors.muted,
                        fontWeight:
                            unread > 0 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    if (lastAt != null)
                      Text(
                        AppDateFormatter.daysBetween(
                          lastAt,
                          languageCode:
                              Localizations.localeOf(context).languageCode,
                        ),
                        style: context.textStyles.caption
                            .copyWith(color: context.colors.muted),
                      ),
                  ],
                ),
              ),
              if (unread > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: context.colors.accent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$unread',
                    style: context.textStyles.caption.copyWith(
                      color: context.colors.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
