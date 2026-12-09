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
import 'package:swap_me/core/widgets/loaders/app_shimmer_list.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/core/widgets/states/app_state_view.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_card.dart';
import 'package:swap_me/features/matching/data/smart_matching.dart';
import 'package:swap_me/features/matching/data/triple_swap.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/features/swap_requests/data/model/swap_request_model.dart';

/// «مطابقات لك»: phase D reciprocal matches plus phase E triple
/// swaps — my started chains with each party's state, suggested
/// A->B->C->A chains, then the pairwise matches. All computed in
/// the app from the loaded ads, strongest first.
class MatchesView extends StatefulWidget {
  const MatchesView({super.key});
  static const String routeName = AppPaths.matches;

  @override
  State<MatchesView> createState() => _MatchesViewState();
}

class _MatchesViewState extends State<MatchesView> {
  @override
  void initState() {
    super.initState();
    final cubit = SwapCubit.get(context);
    cubit.getAdsData();
    cubit.getMyAdsData(cubit.userModel?.uId ?? AppSession.userId);
    cubit.getBlockedData();
    cubit.getSwapRequestsData();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.matchesForYou, style: context.textStyles.headline),
      ),
      body: BlocBuilder<SwapCubit, SwapStates>(
        builder: (context, state) {
          final cubit = SwapCubit.get(context);
          final matches = cubit.smartMatches;
          final proposals = cubit.tripleChainProposals;
          final chains = cubit.tripleChainGroups;
          if (cubit.adsLoading && cubit.ads.isEmpty) {
            return const AppShimmerList();
          }
          if (cubit.adsError != null && cubit.ads.isEmpty) {
            return AppErrorView(onRetry: cubit.getAdsData);
          }
          if (matches.isEmpty && proposals.isEmpty && chains.isEmpty) {
            return AppEmptyView(
              iconPath: AppAssets.iconMatch,
              title: l10n.noMatchesYet,
              body: l10n.noMatchesBody,
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              await cubit.getAdsData();
              cubit.getMyAdsData(cubit.userModel?.uId ?? AppSession.userId);
              await cubit.getSwapRequestsData();
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (chains.isNotEmpty) ...[
                  _SectionTitle(
                    iconPath: AppAssets.iconChain,
                    title: l10n.myTripleChains,
                  ),
                  Gaps.h12,
                  for (final group in chains) ...[
                    _ChainGroupCard(group: group),
                    Gaps.h12,
                  ],
                  Gaps.h8,
                ],
                _SectionTitle(
                  iconPath: AppAssets.iconChain,
                  title: l10n.tripleSwapsTitle,
                ),
                Gaps.h8,
                Text(
                  l10n.tripleSwapsBody,
                  style: context.textStyles.body
                      .copyWith(color: context.colors.muted),
                ),
                Gaps.h12,
                if (proposals.isEmpty)
                  Text(
                    l10n.noTripleSwapsYet,
                    style: context.textStyles.body
                        .copyWith(color: context.colors.muted),
                  )
                else
                  for (final proposal in proposals) ...[
                    _TripleProposalCard(proposal: proposal),
                    Gaps.h12,
                  ],
                Gaps.h8,
                _SectionTitle(
                  iconPath: AppAssets.iconMatch,
                  title: l10n.matchesForYou,
                ),
                Gaps.h8,
                Text(
                  l10n.matchesForYouBody,
                  style: context.textStyles.body
                      .copyWith(color: context.colors.muted),
                ),
                Gaps.h12,
                if (matches.isEmpty)
                  Text(
                    l10n.noMatchesBody,
                    style: context.textStyles.body
                        .copyWith(color: context.colors.muted),
                  )
                else
                  for (final match in matches) ...[
                    _MatchCard(match: match),
                    Gaps.h12,
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.iconPath, required this.title});

  final String iconPath;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIcon(iconPath, color: context.colors.accent),
        Gaps.w8,
        Expanded(
          child: Text(title, style: context.textStyles.headline),
        ),
      ],
    );
  }
}

String _wantsLabel(String swapProduct, String swapCategory) =>
    swapProduct.isNotEmpty ? swapProduct : swapCategory;

class _TripleProposalCard extends StatelessWidget {
  const _TripleProposalCard({required this.proposal});

  final TripleChainProposal proposal;

  String _reasonLabel(BuildContext context, TripleChainReason reason) {
    final l10n = context.l10n;
    return switch (reason) {
      TripleChainReason.exactProductAllWays => l10n.tripleReasonExact,
      TripleChainReason.categoryAllWays => l10n.tripleReasonCategory,
      TripleChainReason.sameCityAll => l10n.tripleReasonSameCity,
      TripleChainReason.pureSwapAll => l10n.tripleReasonPureSwap,
    };
  }

  Future<void> _confirmStart(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = SwapCubit.get(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.startTripleSwapTitle),
        content: Text(l10n.startTripleSwapBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.startTripleSwap),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final result = await cubit.startTripleSwap(proposal);
    if (!context.mounted) return;
    showAppToast(
      text: switch (result) {
        'started' => l10n.tripleSwapStarted,
        'already_active' => l10n.tripleSwapAlreadyActive,
        _ => l10n.tripleSwapStartFailed,
      },
      state: result == 'started' ? AppToastState.success : AppToastState.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final cubit = SwapCubit.get(context);
    final ads = proposal.ads;
    final labels = [l10n.tripleYourAd, l10n.tripleSecondAd, l10n.tripleThirdAd];
    return Card(
      color: colors.background,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppIcon(AppAssets.iconChain, color: colors.accent),
                Gaps.w8,
                Expanded(
                  child: Text(
                    l10n.tripleChainStrength(proposal.score),
                    style:
                        context.textStyles.title.copyWith(color: colors.accent),
                  ),
                ),
              ],
            ),
            Gaps.h8,
            for (var i = 0; i < 3; i++) ...[
              Text(
                '${labels[i]}: «${ads[i].name}» • ${l10n.tripleWants}: '
                '${_wantsLabel(ads[i].swapProductName, ads[i].swapCategoryName)}',
                style: context.textStyles.body,
              ),
              if (i < 2) Gaps.h4,
            ],
            Gaps.h8,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final reason in proposal.reasons)
                  Chip(
                    label: Text(_reasonLabel(context, reason)),
                    backgroundColor: colors.surface,
                    side: BorderSide(color: colors.border),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            Gaps.h12,
            AppButton.accent(
              iconPath: AppAssets.iconChain,
              label: l10n.startTripleSwap,
              isLoading: cubit.tripleSwapStarting,
              onPressed: cubit.tripleSwapStarting
                  ? null
                  : () => _confirmStart(context),
            ),
            Gaps.h8,
            AdCard(ad: proposal.secondAd),
            Gaps.h8,
            AdCard(ad: proposal.thirdAd),
          ],
        ),
      ),
    );
  }
}

/// A started chain: the three ads, each party's consent state, and
/// (for the initiator, while active) a cancel-chain action.
class _ChainGroupCard extends StatelessWidget {
  const _ChainGroupCard({required this.group});

  final TripleChainGroup group;

  String _stateLabel(BuildContext context) {
    final l10n = context.l10n;
    return switch (group.state) {
      TripleChainState.pending => l10n.chainStatePending,
      TripleChainState.partiallyAccepted => l10n.chainStatePartiallyAccepted,
      TripleChainState.fullyAccepted => l10n.chainStateFullyAccepted,
      TripleChainState.cancelled => l10n.chainStateCancelled,
    };
  }

  String _legStatusLabel(BuildContext context, SwapRequestModel? leg) {
    final l10n = context.l10n;
    return switch (leg?.status) {
      SwapRequestStatus.accepted ||
      SwapRequestStatus.completed =>
        l10n.statusAccepted,
      SwapRequestStatus.rejected => l10n.statusRejected,
      SwapRequestStatus.cancelled => l10n.statusCancelled,
      SwapRequestStatus.pending || null => l10n.statusPending,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final cubit = SwapCubit.get(context);
    final myId = AppSession.userId;
    final partyLabels = [
      l10n.chainInitiator,
      l10n.chainSecondParty,
      l10n.chainThirdParty,
    ];
    final partyStates = [
      l10n.chainConsented,
      _legStatusLabel(context, group.firstLeg),
      _legStatusLabel(context, group.secondLeg),
    ];
    return Card(
      color: colors.background,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppIcon(AppAssets.iconChain, color: colors.accent),
                Gaps.w8,
                Expanded(
                  child: Text(
                    group.adNames.map((name) => '«$name»').join(' ⇄ '),
                    style: context.textStyles.title,
                  ),
                ),
              ],
            ),
            Gaps.h8,
            Text(
              _stateLabel(context),
              style: context.textStyles.body.copyWith(
                color: group.state == TripleChainState.cancelled
                    ? colors.error
                    : colors.muted,
              ),
            ),
            Gaps.h8,
            for (var i = 0; i < 3 && i < group.adNames.length; i++) ...[
              Text(
                '${partyLabels[i]}: «${group.adNames[i]}» — ${partyStates[i]}',
                style: context.textStyles.body,
              ),
              if (i < 2) Gaps.h4,
            ],
            if (group.isActive && group.initiatorId == myId) ...[
              Gaps.h12,
              AppButton.outlined(
                label: l10n.cancelTripleChain,
                onPressed: () async {
                  final ok = await cubit.cancelTripleChain(group);
                  if (!context.mounted) return;
                  showAppToast(
                    text:
                        ok ? l10n.chainStateCancelled : l10n.somethingWentWrong,
                    state: ok ? AppToastState.success : AppToastState.error,
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.match});

  final SmartMatch match;

  String _reasonLabel(BuildContext context, MatchReason reason) {
    final l10n = context.l10n;
    return switch (reason) {
      MatchReason.exactProductBothWays => l10n.matchReasonExact,
      MatchReason.categoryBothWays => l10n.matchReasonCategory,
      MatchReason.sameCity => l10n.matchReasonSameCity,
      MatchReason.pureSwapBoth => l10n.matchReasonPureSwap,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: colors.background,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppIcon(AppAssets.iconMatch, color: colors.accent),
                    Gaps.w8,
                    Expanded(
                      child: Text(
                        l10n.matchScore(match.score),
                        style: context.textStyles.title
                            .copyWith(color: colors.accent),
                      ),
                    ),
                  ],
                ),
                Gaps.h8,
                Text(
                  '${l10n.yourAd}: «${match.myAd.name}» • '
                  '${l10n.yourAdWants}: ${_wantsLabel(match.myAd.swapProductName, match.myAd.swapCategoryName)}',
                  style: context.textStyles.body,
                ),
                Gaps.h4,
                Text(
                  '${l10n.theirAdWants}: ${_wantsLabel(match.theirAd.swapProductName, match.theirAd.swapCategoryName)}',
                  style: context.textStyles.body.copyWith(color: colors.muted),
                ),
                Gaps.h8,
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final reason in match.reasons)
                      Chip(
                        label: Text(_reasonLabel(context, reason)),
                        backgroundColor: colors.surface,
                        side: BorderSide(color: colors.border),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Gaps.h8,
        AdCard(ad: match.theirAd),
      ],
    );
  }
}
