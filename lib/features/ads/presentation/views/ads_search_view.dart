import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/widgets/inputs/app_text_field.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/core/widgets/loaders/app_shimmer_list.dart';
import 'package:swap_me/core/widgets/states/app_state_view.dart';
import 'package:swap_me/features/ads/data/ad_options.dart';
import 'package:swap_me/features/ads/data/discovery.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_card.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_meta_widgets.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';

/// Search and filter across all ads: free text plus a category chip
/// filter, with shimmer loading, honest empty and error states.
class AdsSearchView extends StatefulWidget {
  const AdsSearchView({super.key});
  static const String routeName = AppPaths.adsSearch;

  @override
  State<AdsSearchView> createState() => _AdsSearchViewState();
}

class _AdsSearchViewState extends State<AdsSearchView> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final cubit = SwapCubit.get(context);
    _searchController.text = cubit.adsSearchQuery;
    if (cubit.ads.isEmpty && !cubit.adsLoading) {
      cubit.getAdsData();
    }
    if (cubit.favoriteIds.isEmpty) {
      cubit.getFavoritesData();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.searchAds, style: context.textStyles.headline),
      ),
      body: BlocConsumer<SwapCubit, SwapStates>(
        listener: (context, state) {
          if (state is SaveSearchSuccessState) {
            showAppToast(
              text: l10n.searchSaved,
              state: AppToastState.success,
            );
          }
          if (state is SaveSearchErrorState) {
            showAppToast(
              text: state.error == 'Duplicate search'
                  ? l10n.searchAlreadySaved
                  : state.error == 'Empty search'
                      ? l10n.saveSearchEmpty
                      : l10n.saveSearchFailed,
              state: AppToastState.warning,
            );
          }
        },
        builder: (context, state) {
          final cubit = SwapCubit.get(context);
          final results = cubit.filteredAds;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: AppTextField(
                  controller: _searchController,
                  hintText: l10n.searchHint,
                  suffixIconPath: AppAssets.iconSearch,
                  onChanged: cubit.setAdsSearchQuery,
                  onFieldSubmitted: cubit.recordSearchQuery,
                ),
              ),
              if (_searchController.text.trim().isEmpty &&
                  cubit.searchHistory.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.recentSearches,
                          style: context.textStyles.title,
                        ),
                      ),
                      TextButton(
                        onPressed: cubit.clearSearchHistory,
                        child: Text(l10n.clearSearchHistory),
                      ),
                    ],
                  ),
                ),
                _chipRow(context, [
                  for (final entry in cubit.searchHistory)
                    _chip(
                      context,
                      label: entry,
                      selected: false,
                      onTap: () {
                        _searchController.text = entry;
                        cubit.setAdsSearchQuery(entry);
                        cubit.recordSearchQuery(entry);
                      },
                    ),
                ]),
              ],
              _chipRow(context, [
                for (final sort in AdsSort.values)
                  _chip(
                    context,
                    label: switch (sort) {
                      AdsSort.newest => l10n.sortNewest,
                      AdsSort.oldest => l10n.sortOldest,
                      AdsSort.mostViewed => l10n.sortMostViewed,
                      AdsSort.mostFavorited => l10n.sortMostFavorited,
                    },
                    selected: cubit.adsSort == sort,
                    onTap: () => cubit.setAdsSort(sort),
                  ),
              ]),
              _chipRow(context, [
                _chip(
                  context,
                  label: l10n.allCategories,
                  selected: cubit.adsCategoryFilter == null,
                  onTap: () => cubit.setAdsCategoryFilter(null),
                ),
                for (final category in cubit.adsFilterCategories)
                  _chip(
                    context,
                    label: category,
                    selected: cubit.adsCategoryFilter == category,
                    onTap: () => cubit.setAdsCategoryFilter(
                      cubit.adsCategoryFilter == category ? null : category,
                    ),
                  ),
              ]),
              _chipRow(context, [
                _chip(
                  context,
                  label: l10n.allCities,
                  selected: cubit.adsCityFilter == null,
                  onTap: () => cubit.setAdsCityFilter(null),
                ),
                for (final cityId in cubit.adsFilterCities)
                  _chip(
                    context,
                    label: AdOptions.cityLabel(
                      cityId,
                      Localizations.localeOf(context).languageCode,
                    ),
                    selected: cubit.adsCityFilter == cityId,
                    onTap: () => cubit.setAdsCityFilter(
                      cubit.adsCityFilter == cityId ? null : cityId,
                    ),
                  ),
              ]),
              _chipRow(context, [
                _chip(
                  context,
                  label: l10n.allConditions,
                  selected: cubit.adsConditionFilter == null,
                  onTap: () => cubit.setAdsConditionFilter(null),
                ),
                for (final condition in cubit.adsFilterConditions)
                  _chip(
                    context,
                    label: conditionLabel(context, condition),
                    selected: cubit.adsConditionFilter == condition,
                    onTap: () => cubit.setAdsConditionFilter(
                      cubit.adsConditionFilter == condition ? null : condition,
                    ),
                  ),
                _chip(
                  context,
                  label: l10n.pureSwap,
                  selected: cubit.adsCashFilter == AdOptions.cashPureSwap,
                  onTap: () => cubit.setAdsCashFilter(
                    cubit.adsCashFilter == AdOptions.cashPureSwap
                        ? null
                        : AdOptions.cashPureSwap,
                  ),
                ),
                _chip(
                  context,
                  label: l10n.cashDifferenceAllowed,
                  selected: cubit.adsCashFilter == AdOptions.cashAllowed,
                  onTap: () => cubit.setAdsCashFilter(
                    cubit.adsCashFilter == AdOptions.cashAllowed
                        ? null
                        : AdOptions.cashAllowed,
                  ),
                ),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: AppButton.outlined(
                  label: l10n.saveSearch,
                  iconPath: AppAssets.iconBookmark,
                  isLoading: cubit.savedSearchSaving,
                  onPressed: cubit.saveCurrentSearch,
                ),
              ),
              Expanded(child: _body(context, cubit, results.length)),
            ],
          );
        },
      ),
    );
  }

  Widget _chipRow(BuildContext context, List<Widget> chips) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: chips,
      ),
    );
  }

  Widget _chip(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: colors.primary,
        backgroundColor: colors.surface,
        labelStyle: TextStyle(
          color: selected ? colors.onPrimary : colors.onSurface,
        ),
        side: BorderSide(color: selected ? colors.primary : colors.border),
        showCheckmark: false,
      ),
    );
  }

  Widget _body(BuildContext context, SwapCubit cubit, int resultCount) {
    final l10n = context.l10n;
    if (cubit.adsLoading && cubit.ads.isEmpty) {
      return const AppShimmerList();
    }
    if (cubit.adsError != null && cubit.ads.isEmpty) {
      return AppErrorView(onRetry: cubit.getAdsData);
    }
    if (resultCount == 0) {
      return AppEmptyView(
        iconPath: AppAssets.iconSearch,
        title: cubit.visibleAds.isEmpty ? l10n.noAdsYet : l10n.noSearchResults,
        body: cubit.visibleAds.isEmpty ? null : l10n.noSearchResultsBody,
      );
    }
    final results = cubit.filteredAds;
    return RefreshIndicator(
      onRefresh: cubit.getAdsData,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: results.length,
        separatorBuilder: (_, __) => Gaps.h12,
        itemBuilder: (context, index) => AdCard(
          ad: results[index],
          onTap: () => cubit.recordSearchQuery(cubit.adsSearchQuery),
        ),
      ),
    );
  }
}
