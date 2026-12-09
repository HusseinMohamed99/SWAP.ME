import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/loaders/app_shimmer_list.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/core/widgets/states/app_state_view.dart';
import 'package:swap_me/features/ads/data/ad_options.dart';
import 'package:swap_me/features/ads/data/saved_search_model.dart';
import 'package:swap_me/features/ads/presentation/views/ads_search_view.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_meta_widgets.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';

/// Saved searches from the profile: tap to run the search again,
/// trash to delete. New matching ads alert in the notifications tab.
class SavedSearchesView extends StatefulWidget {
  const SavedSearchesView({super.key});
  static const String routeName = AppPaths.savedSearches;

  @override
  State<SavedSearchesView> createState() => _SavedSearchesViewState();
}

class _SavedSearchesViewState extends State<SavedSearchesView> {
  @override
  void initState() {
    super.initState();
    SwapCubit.get(context).getSavedSearchesData();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.savedSearches, style: context.textStyles.headline),
      ),
      body: BlocConsumer<SwapCubit, SwapStates>(
        listener: (context, state) {
          if (state is DeleteSavedSearchSuccessState) {
            showAppToast(
              text: l10n.savedSearchDeleted,
              state: AppToastState.success,
            );
          }
          if (state is DeleteSavedSearchErrorState) {
            showAppToast(
              text: l10n.somethingWentWrong,
              state: AppToastState.error,
            );
          }
        },
        builder: (context, state) {
          final cubit = SwapCubit.get(context);
          if (cubit.savedSearchesLoading && cubit.savedSearches.isEmpty) {
            return const AppShimmerList();
          }
          if (cubit.savedSearchesError != null && cubit.savedSearches.isEmpty) {
            return AppErrorView(onRetry: cubit.getSavedSearchesData);
          }
          if (cubit.savedSearches.isEmpty) {
            return AppEmptyView(
              iconPath: AppAssets.iconBookmark,
              title: l10n.noSavedSearchesYet,
              body: l10n.noSavedSearchesBody,
            );
          }
          return RefreshIndicator(
            onRefresh: cubit.getSavedSearchesData,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: cubit.savedSearches.length,
              separatorBuilder: (_, __) => Gaps.h12,
              itemBuilder: (context, index) {
                final search = cubit.savedSearches[index];
                return Card(
                  child: ListTile(
                    leading: AppIcon(
                      AppAssets.iconBookmark,
                      color: context.colors.accent,
                    ),
                    title: Text(_title(context, search)),
                    subtitle: Text(
                      _subtitle(context, search),
                      style: context.textStyles.caption
                          .copyWith(color: context.colors.muted),
                    ),
                    trailing: IconButton(
                      tooltip: l10n.deleteSavedSearch,
                      icon: AppIcon(
                        AppAssets.iconTrash,
                        color: context.colors.error,
                      ),
                      onPressed: () => cubit.deleteSavedSearch(search),
                    ),
                    onTap: () {
                      cubit.applySavedSearch(search);
                      Navigator.pushNamed(context, AdsSearchView.routeName);
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _title(BuildContext context, SavedSearchModel search) {
    if (search.query.isNotEmpty) return '«${search.query}»';
    if (search.categoryName.isNotEmpty) return search.categoryName;
    return context.l10n.savedSearches;
  }

  String _subtitle(BuildContext context, SavedSearchModel search) {
    final l10n = context.l10n;
    final parts = <String>[
      if (search.categoryName.isNotEmpty) search.categoryName,
      if (search.cityId.isNotEmpty)
        AdOptions.cityLabel(
          search.cityId,
          Localizations.localeOf(context).languageCode,
        ),
      if (search.condition.isNotEmpty)
        conditionLabel(context, search.condition),
    ];
    return parts.isEmpty ? l10n.savedSearchAny : parts.join(' • ');
  }
}
