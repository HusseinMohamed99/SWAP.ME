import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/core/auth/app_session.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/loaders/app_shimmer_list.dart';
import 'package:swap_me/core/widgets/states/app_state_view.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_card.dart';
import 'package:swap_me/features/matching/data/smart_matching.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';

/// «مطابقات لك»: reciprocal smart matches computed in the app from
/// my available ads against everyone else's, strongest first.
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
          if (cubit.adsLoading && cubit.ads.isEmpty) {
            return const AppShimmerList();
          }
          if (cubit.adsError != null && cubit.ads.isEmpty) {
            return AppErrorView(onRetry: cubit.getAdsData);
          }
          if (matches.isEmpty) {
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
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: matches.length + 1,
              separatorBuilder: (_, __) => Gaps.h12,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Text(
                    l10n.matchesForYouBody,
                    style: context.textStyles.body
                        .copyWith(color: context.colors.muted),
                  );
                }
                return _MatchCard(match: matches[index - 1]);
              },
            ),
          );
        },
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
                  '${l10n.yourAdWants}: ${match.myAd.swapProductName.isNotEmpty ? match.myAd.swapProductName : match.myAd.swapCategoryName}',
                  style: context.textStyles.body,
                ),
                Gaps.h4,
                Text(
                  '${l10n.theirAdWants}: ${match.theirAd.swapProductName.isNotEmpty ? match.theirAd.swapProductName : match.theirAd.swapCategoryName}',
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
