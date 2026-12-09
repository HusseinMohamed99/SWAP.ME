import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/core/auth/app_session.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/core/widgets/inputs/app_text_field.dart';
import 'package:swap_me/core/widgets/loaders/app_shimmer_list.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/core/widgets/states/app_state_view.dart';
import 'package:swap_me/features/chat/data/model/chat_models.dart';
import 'package:swap_me/features/ratings/presentation/widgets/swap_completion_actions.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/features/swap_requests/data/model/swap_request_model.dart';

/// One swap conversation: text, photo (Cloudinary) and meeting-place
/// messages between the two parties of an accepted/completed swap,
/// with the completion/rating actions pinned above the messages.
///
/// The route argument is the [SwapRequestModel]; the live copy from
/// the cubit wins when present so status changes show immediately.
class ChatView extends StatefulWidget {
  const ChatView({super.key});
  static const String routeName = AppPaths.chat;

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  bool _opened = false;
  SwapCubit? _cubit;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    final request =
        ModalRoute.of(context)?.settings.arguments as SwapRequestModel?;
    _cubit = SwapCubit.get(context);
    if (request != null) {
      _cubit!.openChat(request);
    }
  }

  @override
  void dispose() {
    _cubit?.closeChat();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  SwapRequestModel? _liveRequest(SwapCubit cubit, SwapRequestModel? passed) {
    if (passed == null) return null;
    for (final request in [
      ...cubit.incomingSwapRequests,
      ...cubit.outgoingSwapRequests,
    ]) {
      if (request.id == passed.id) return request;
    }
    return passed;
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final passed =
        ModalRoute.of(context)?.settings.arguments as SwapRequestModel?;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          passed == null
              ? l10n.chatTitle
              : '${passed.senderAdName} ⇄ ${passed.receiverAdName}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textStyles.title,
        ),
      ),
      body: BlocConsumer<SwapCubit, SwapStates>(
        listener: (context, state) {
          if (state is GetChatMessagesSuccessState ||
              state is SendChatMessageSuccessState) {
            _scrollToBottom();
          }
          if (state is SendChatMessageErrorState) {
            showAppToast(
              text: l10n.messageFailed,
              state: AppToastState.error,
            );
          }
        },
        builder: (context, state) {
          final cubit = SwapCubit.get(context);
          final request = _liveRequest(cubit, passed);
          if (request == null || !request.canChatBy(AppSession.userId)) {
            return AppEmptyView(
              iconPath: AppAssets.iconChat,
              title: l10n.chatTitle,
              body: l10n.chatUnavailable,
            );
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: SwapCompletionActions(request: request),
              ),
              Expanded(child: _messages(context, cubit, request)),
              _composer(context, cubit, request),
            ],
          );
        },
      ),
    );
  }

  Widget _messages(
    BuildContext context,
    SwapCubit cubit,
    SwapRequestModel request,
  ) {
    final l10n = context.l10n;
    if (cubit.chatMessagesLoading && cubit.chatMessages.isEmpty) {
      return const AppShimmerList(itemCount: 4);
    }
    if (cubit.chatMessagesError != null && cubit.chatMessages.isEmpty) {
      return AppErrorView(onRetry: () => cubit.openChat(request));
    }
    if (cubit.chatMessages.isEmpty) {
      return AppEmptyView(
        iconPath: AppAssets.iconChat,
        title: l10n.noMessagesYet,
        body: l10n.noMessagesBody,
      );
    }
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: cubit.chatMessages.length,
      itemBuilder: (context, index) =>
          _MessageBubble(message: cubit.chatMessages[index]),
    );
  }

  Widget _composer(
    BuildContext context,
    SwapCubit cubit,
    SwapRequestModel request,
  ) {
    final l10n = context.l10n;
    final busy = cubit.chatSending || cubit.chatImageSending;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IconButton(
              tooltip: l10n.sendPhoto,
              onPressed: busy ? null : () => cubit.sendChatImage(request),
              icon: cubit.chatImageSending
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: context.colors.accent,
                      ),
                    )
                  : AppIcon(
                      AppAssets.iconImage,
                      color: context.colors.accent,
                    ),
            ),
            IconButton(
              tooltip: l10n.shareMeetingPlace,
              onPressed: busy ? null : () => _shareLocation(context, request),
              icon: AppIcon(
                AppAssets.iconLocation,
                color: context.colors.accent,
              ),
            ),
            Expanded(
              child: AppTextField(
                controller: _messageController,
                hintText: l10n.messageHint,
                maxLines: 4,
                maxLength: ChatMessageModel.maxTextLength,
                onFieldSubmitted: (_) => _sendText(cubit, request),
              ),
            ),
            Gaps.w8,
            IconButton(
              tooltip: l10n.sendMessage,
              onPressed: busy ? null : () => _sendText(cubit, request),
              icon: AppIcon(
                AppAssets.iconSend,
                color: context.colors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendText(SwapCubit cubit, SwapRequestModel request) async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    final ok = await cubit.sendChatText(request, text);
    if (ok && mounted) _messageController.clear();
  }

  /// Meeting place is typed by hand (place/time text plus optional
  /// coordinates) — no maps or location packages by design.
  Future<void> _shareLocation(
    BuildContext context,
    SwapRequestModel request,
  ) async {
    final l10n = context.l10n;
    final cubit = SwapCubit.get(context);
    final placeController = TextEditingController();
    final coordinatesController = TextEditingController();
    final agreed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.shareMeetingPlace,
              textAlign: TextAlign.center,
              style: sheetContext.textStyles.headline,
            ),
            Gaps.h16,
            AppTextField(
              controller: placeController,
              labelText: l10n.meetingPlace,
              hintText: l10n.meetingPlaceHint,
              maxLines: 2,
              maxLength: ChatMessageModel.maxLocationTextLength,
              suffixIconPath: AppAssets.iconLocation,
            ),
            Gaps.h12,
            AppTextField(
              controller: coordinatesController,
              labelText: l10n.coordinatesOptional,
              hintText: l10n.coordinatesHint,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
            ),
            Gaps.h16,
            AppButton.accent(
              label: l10n.send,
              iconPath: AppAssets.iconLocation,
              onPressed: () => Navigator.pop(sheetContext, true),
            ),
          ],
        ),
      ),
    );
    if (agreed != true || !context.mounted) return;
    final place = placeController.text.trim();
    if (place.isEmpty) {
      showAppToast(
        text: l10n.meetingPlaceRequired,
        state: AppToastState.error,
      );
      return;
    }
    final coordinatesText = coordinatesController.text.trim();
    (double, double)? coordinates;
    if (coordinatesText.isNotEmpty) {
      coordinates = ChatMessageModel.parseCoordinatePair(coordinatesText);
      if (coordinates == null) {
        showAppToast(
          text: l10n.coordinatesInvalid,
          state: AppToastState.error,
        );
        return;
      }
    }
    await cubit.sendChatLocation(
      request,
      locationText: place,
      latitude: coordinates?.$1,
      longitude: coordinates?.$2,
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessageModel message;

  @override
  Widget build(BuildContext context) {
    final mine = message.isMine(AppSession.userId);
    final colors = context.colors;
    final created = DateTime.tryParse(message.createdAt);
    final time = created == null
        ? ''
        : '${created.hour.toString().padLeft(2, '0')}:'
            '${created.minute.toString().padLeft(2, '0')}';
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        decoration: BoxDecoration(
          color: mine ? colors.accent : colors.surface,
          borderRadius: BorderRadiusDirectional.only(
            topStart: const Radius.circular(18),
            topEnd: const Radius.circular(18),
            bottomStart: Radius.circular(mine ? 18 : 4),
            bottomEnd: Radius.circular(mine ? 4 : 18),
          ),
          border: mine ? null : Border.all(color: colors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _content(context, mine),
            if (time.isNotEmpty) ...[
              Gaps.h4,
              Text(
                time,
                style: context.textStyles.caption.copyWith(
                  color: mine ? colors.onPrimary : colors.muted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, bool mine) {
    final colors = context.colors;
    final textColor = mine ? colors.onPrimary : colors.onSurface;
    return switch (message.type) {
      ChatMessageType.text => Text(
          message.text,
          style: context.textStyles.body.copyWith(color: textColor),
        ),
      ChatMessageType.image => ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AppNetworkImage(
            imageUrl: message.imageUrl,
            width: 220,
            height: 220,
            fit: BoxFit.cover,
          ),
        ),
      ChatMessageType.location => Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIcon(
              AppAssets.iconLocation,
              size: 24,
              color: mine ? colors.onPrimary : colors.accent,
            ),
            Gaps.w8,
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.meetingPlace,
                    style: context.textStyles.caption.copyWith(
                      color: mine ? colors.onPrimary : colors.muted,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    message.locationText,
                    style: context.textStyles.body.copyWith(color: textColor),
                  ),
                  if (message.latitude != null && message.longitude != null)
                    Text(
                      '${message.latitude}, ${message.longitude}',
                      style: context.textStyles.caption.copyWith(
                        color: mine ? colors.onPrimary : colors.muted,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
    };
  }
}
