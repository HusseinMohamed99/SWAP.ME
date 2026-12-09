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
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/core/widgets/loaders/app_shimmer_list.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/core/widgets/states/app_state_view.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/features/swap_requests/data/model/swap_request_model.dart';
import 'package:swap_me/features/chat/presentation/views/chat_view.dart';
import 'package:swap_me/features/ratings/presentation/widgets/swap_completion_actions.dart';
import 'package:swap_me/features/matching/data/triple_swap.dart';

/// Swap requests: incoming (accept/reject) and outgoing (cancel),
/// in the Baddilha identity with honest loading/empty/error states.
class SwapRequestsView extends StatefulWidget {
  const SwapRequestsView({super.key});
  static const String routeName = AppPaths.swapRequests;

  @override
  State<SwapRequestsView> createState() => _SwapRequestsViewState();
}

class _SwapRequestsViewState extends State<SwapRequestsView> {
  bool _incoming = true;

  @override
  void initState() {
    super.initState();
    SwapCubit.get(context).getSwapRequestsData();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(l10n.swapRequests, style: context.textStyles.title),
      ),
      body: BlocConsumer<SwapCubit, SwapStates>(
        listener: (context, state) {
          if (state is RespondSwapRequestSuccessState) {
            showAppToast(
              text: l10n.swapRequests,
              state: AppToastState.success,
            );
          }
          if (state is RespondSwapRequestErrorState) {
            showAppToast(
              text: l10n.somethingWentWrong,
              state: AppToastState.error,
            );
          }
        },
        builder: (context, state) {
          final cubit = SwapCubit.get(context);
          // Phase C: requests from/to a blocked user are hidden.
          final requests = _incoming
              ? cubit.visibleIncomingSwapRequests
              : cubit.visibleOutgoingSwapRequests;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: _TabButton(
                        label: cubit.pendingIncomingSwapRequestsCount > 0
                            ? '${l10n.incomingRequests} '
                                '(${cubit.pendingIncomingSwapRequestsCount})'
                            : l10n.incomingRequests,
                        selected: _incoming,
                        onTap: () => setState(() => _incoming = true),
                      ),
                    ),
                    Gaps.w12,
                    Expanded(
                      child: _TabButton(
                        label: l10n.outgoingRequests,
                        selected: !_incoming,
                        onTap: () => setState(() => _incoming = false),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _body(context, cubit, requests)),
            ],
          );
        },
      ),
    );
  }

  Widget _body(
    BuildContext context,
    SwapCubit cubit,
    List<SwapRequestModel> requests,
  ) {
    final l10n = context.l10n;
    if (cubit.swapRequestsLoading && requests.isEmpty) {
      return const AppShimmerList();
    }
    if (cubit.swapRequestsError != null && requests.isEmpty) {
      return AppErrorView(onRetry: cubit.getSwapRequestsData);
    }
    if (requests.isEmpty) {
      return AppEmptyView(
        iconPath: AppAssets.iconSwap,
        title: _incoming ? l10n.noIncomingRequests : l10n.noOutgoingRequests,
        body: _incoming
            ? l10n.noIncomingRequestsBody
            : l10n.noOutgoingRequestsBody,
      );
    }
    return RefreshIndicator(
      onRefresh: cubit.getSwapRequestsData,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: requests.length,
        separatorBuilder: (_, __) => Gaps.h12,
        itemBuilder: (context, index) => _RequestCard(
          request: requests[index],
          incoming: _incoming,
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected ? colors.accent : colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: context.textStyles.title.copyWith(
              color: selected ? colors.onPrimary : colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request, required this.incoming});

  final SwapRequestModel request;
  final bool incoming;

  String _chainNote(BuildContext context, SwapCubit cubit) {
    final l10n = context.l10n;
    final group = cubit.chainGroupFor(request);
    final names = request.chainAdNames.map((name) => '«$name»').join(' ⇄ ');
    final stateNote = switch (group?.state) {
      TripleChainState.fullyAccepted => l10n.chainStateFullyAccepted,
      TripleChainState.cancelled => l10n.chainStateCancelled,
      TripleChainState.partiallyAccepted => request.isAccepted
          ? l10n.chainWaitingOtherNote
          : l10n.chainStatePartiallyAccepted,
      TripleChainState.pending || null => l10n.chainStatePending,
    };
    return '${l10n.tripleSwapsTitle}: $names\n'
        '${l10n.chainLegNote}\n$stateNote';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = SwapCubit.get(context);
    final responding = cubit.swapRequestRespondingId == request.id;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _AdThumb(image: request.senderAdImage),
                Gaps.w8,
                AppIcon(
                  AppAssets.iconSwap,
                  size: 26,
                  color: context.colors.accent,
                ),
                Gaps.w8,
                _AdThumb(image: request.receiverAdImage),
                Gaps.w12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.senderAdName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.title,
                      ),
                      Text(
                        '${l10n.offeredInExchange} ${request.receiverAdName}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.caption
                            .copyWith(color: context.colors.muted),
                      ),
                    ],
                  ),
                ),
                _StatusChip(status: request.status),
              ],
            ),
            if (request.message.isNotEmpty) ...[
              Gaps.h8,
              Text(request.message, style: context.textStyles.body),
            ],
            if (request.isChainLeg) ...[
              Gaps.h8,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppIcon(
                    AppAssets.iconChain,
                    size: 18,
                    color: context.colors.accent,
                  ),
                  Gaps.w8,
                  Expanded(
                    child: Text(
                      _chainNote(context, cubit),
                      style: context.textStyles.caption
                          .copyWith(color: context.colors.muted),
                    ),
                  ),
                ],
              ),
            ],
            Gaps.h8,
            Row(
              children: [
                AppIcon(
                  AppAssets.iconClock,
                  size: 16,
                  color: context.colors.secondary,
                ),
                Gaps.w4,
                Text(
                  '${l10n.since} ${AppDateFormatter.daysBetween(DateTime.tryParse(request.createdAt) ?? DateTime.now(), languageCode: Localizations.localeOf(context).languageCode)}',
                  style: context.textStyles.caption
                      .copyWith(color: context.colors.muted),
                ),
              ],
            ),
            // Chain legs: chat opens only once BOTH legs accepted,
            // and there is no pairwise confirm/rate step.
            if ((request.isAccepted || request.isCompleted) &&
                (!request.isChainLeg ||
                    cubit.isChainFullyAccepted(request))) ...[
              Gaps.h12,
              AppButton.accent(
                iconPath: AppAssets.iconChat,
                label: l10n.openChat,
                onPressed: () => Navigator.pushNamed(
                  context,
                  ChatView.routeName,
                  arguments: request,
                ),
              ),
              if (!request.isChainLeg) ...[
                Gaps.h12,
                SwapCompletionActions(request: request),
              ],
            ],
            if (request.isPending) ...[
              Gaps.h12,
              if (incoming)
                Row(
                  children: [
                    Expanded(
                      child: AppButton.accent(
                        iconPath: AppAssets.iconCheck,
                        label: l10n.accept,
                        isLoading: responding,
                        onPressed: responding
                            ? null
                            : () => cubit.respondSwapRequest(
                                  request,
                                  SwapRequestStatus.accepted,
                                ),
                      ),
                    ),
                    Gaps.w12,
                    Expanded(
                      child: AppButton.outlined(
                        label: l10n.reject,
                        onPressed: responding
                            ? null
                            : () => cubit.respondSwapRequest(
                                  request,
                                  SwapRequestStatus.rejected,
                                ),
                      ),
                    ),
                  ],
                )
              else
                AppButton.outlined(
                  label: l10n.cancelRequest,
                  isLoading: responding,
                  onPressed: responding
                      ? null
                      : () => cubit.respondSwapRequest(
                            request,
                            SwapRequestStatus.cancelled,
                          ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AdThumb extends StatelessWidget {
  const _AdThumb({required this.image});

  final String image;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AppNetworkImage(
        imageUrl: image,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final SwapRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, color) = switch (status) {
      SwapRequestStatus.pending => (l10n.statusPending, context.colors.warning),
      SwapRequestStatus.accepted => (
          l10n.statusAccepted,
          context.colors.success
        ),
      SwapRequestStatus.rejected => (l10n.statusRejected, context.colors.error),
      SwapRequestStatus.cancelled => (
          l10n.statusCancelled,
          context.colors.muted
        ),
      SwapRequestStatus.completed => (
          l10n.statusCompleted,
          context.colors.accent
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: context.textStyles.caption
            .copyWith(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
