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
import 'package:swap_me/core/widgets/inputs/app_text_field.dart';
import 'package:swap_me/core/widgets/loaders/app_shimmer_list.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/core/widgets/states/app_state_view.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/catalog/data/model/category_model.dart';
import 'package:swap_me/features/catalog/data/model/product_model.dart';
import 'package:swap_me/features/moderation/data/model/moderation_models.dart';
import 'package:swap_me/features/moderation/presentation/widgets/report_sheet.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';

/// Admin panel (phase C), shown only to the admin account — the
/// profile entry and this screen both check the signed-in email,
/// and `firestore.rules` independently require that same email for
/// reading reports, hiding ads and writing categories. Three
/// sections: report review, hidden ads, category management.
class AdminView extends StatefulWidget {
  const AdminView({super.key});
  static const String routeName = AppPaths.admin;

  @override
  State<AdminView> createState() => _AdminViewState();
}

class _AdminViewState extends State<AdminView> {
  int _section = 0;

  @override
  void initState() {
    super.initState();
    final cubit = SwapCubit.get(context);
    if (cubit.isAdmin) {
      cubit.getReportsData();
      cubit.getAdsData();
      cubit.getAdminCategoriesData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(l10n.adminPanel, style: context.textStyles.title),
      ),
      body: BlocBuilder<SwapCubit, SwapStates>(
        builder: (context, state) {
          final cubit = SwapCubit.get(context);
          if (!cubit.isAdmin) {
            return AppEmptyView(
              iconPath: AppAssets.iconShield,
              title: l10n.adminPanel,
              body: l10n.adminOnlyNote,
            );
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: SegmentedButton<int>(
                  segments: [
                    ButtonSegment(
                      value: 0,
                      label: Text(
                        cubit.openReportsCount > 0
                            ? '${l10n.adminReports} '
                                '(${cubit.openReportsCount})'
                            : l10n.adminReports,
                      ),
                    ),
                    ButtonSegment(
                      value: 1,
                      label: Text(l10n.adminHiddenAds),
                    ),
                    ButtonSegment(
                      value: 2,
                      label: Text(l10n.adminCategories),
                    ),
                  ],
                  selected: {_section},
                  onSelectionChanged: (selection) =>
                      setState(() => _section = selection.first),
                ),
              ),
              Expanded(
                child: switch (_section) {
                  0 => _ReportsSection(cubit: cubit),
                  1 => _HiddenAdsSection(cubit: cubit),
                  _ => _CategoriesSection(cubit: cubit),
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ReportsSection extends StatelessWidget {
  const _ReportsSection({required this.cubit});

  final SwapCubit cubit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (cubit.reportsLoading && cubit.reports.isEmpty) {
      return const AppShimmerList();
    }
    if (cubit.reportsError != null && cubit.reports.isEmpty) {
      return AppErrorView(onRetry: cubit.getReportsData);
    }
    if (cubit.reports.isEmpty) {
      return AppEmptyView(
        iconPath: AppAssets.iconFlag,
        title: l10n.noReports,
        body: l10n.noReportsBody,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        for (final report in cubit.reports) ...[
          _ReportCard(cubit: cubit, report: report),
          Gaps.h12,
        ],
      ],
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.cubit, required this.report});

  final SwapCubit cubit;
  final ReportModel report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final busy = cubit.reportActionId == report.id || cubit.adminActionBusy;
    final statusLabel = switch (report.status) {
      ReportStatus.reviewed => l10n.reportReviewed,
      ReportStatus.dismissed => l10n.reportDismissed,
      _ => l10n.reportOpen,
    };
    final statusColor = switch (report.status) {
      ReportStatus.reviewed => context.colors.success,
      ReportStatus.dismissed => context.colors.muted,
      _ => context.colors.error,
    };
    AdsModel? reportedAd;
    if (report.isAdReport) {
      for (final ad in cubit.ads) {
        if (ad.adId == report.targetId) reportedAd = ad;
      }
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppIcon(
                  AppAssets.iconFlag,
                  color: context.colors.error,
                ),
                Gaps.w8,
                Expanded(
                  child: Text(
                    report.isAdReport ? l10n.reportOnAd : l10n.reportOnUser,
                    style: context.textStyles.title,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    statusLabel,
                    style: context.textStyles.caption.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Gaps.h8,
            if (report.targetTitle.trim().isNotEmpty)
              Text(
                report.targetTitle.trim(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.body,
              ),
            Text(
              '${reportReasonLabel(context, report.reason)} • '
              '${report.createdAt.split('T').first}',
              style: context.textStyles.caption
                  .copyWith(color: context.colors.muted),
            ),
            if (report.details.trim().isNotEmpty) ...[
              Gaps.h8,
              Text(report.details.trim(), style: context.textStyles.body),
            ],
            Gaps.h12,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (report.isAdReport)
                  AppButton.outlined(
                    label: (reportedAd?.isHidden ?? false)
                        ? l10n.unhideAd
                        : l10n.hideAd,
                    iconPath: AppAssets.iconEyeOff,
                    width: 150,
                    height: 42,
                    isLoading: busy,
                    onPressed: busy
                        ? null
                        : () async {
                            final hide = !(reportedAd?.isHidden ?? false);
                            final done = await cubit.setAdHidden(
                              report.targetId,
                              hidden: hide,
                            );
                            if (!context.mounted) return;
                            showAppToast(
                              text: done
                                  ? (hide
                                      ? l10n.adHiddenDone
                                      : l10n.adUnhiddenDone)
                                  : l10n.somethingWentWrong,
                              state: done
                                  ? AppToastState.success
                                  : AppToastState.error,
                            );
                          },
                  ),
                if (report.isOpen) ...[
                  AppButton.primary(
                    label: l10n.markReviewed,
                    iconPath: AppAssets.iconCheck,
                    width: 170,
                    height: 42,
                    isLoading: busy,
                    onPressed: busy
                        ? null
                        : () => cubit.reviewReport(
                              report,
                              ReportStatus.reviewed,
                            ),
                  ),
                  AppButton.secondary(
                    label: l10n.dismissReport,
                    width: 140,
                    height: 42,
                    isLoading: busy,
                    onPressed: busy
                        ? null
                        : () => cubit.reviewReport(
                              report,
                              ReportStatus.dismissed,
                            ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HiddenAdsSection extends StatelessWidget {
  const _HiddenAdsSection({required this.cubit});

  final SwapCubit cubit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (cubit.adsLoading && cubit.ads.isEmpty) {
      return const AppShimmerList();
    }
    final hidden = cubit.hiddenAds;
    if (hidden.isEmpty) {
      return AppEmptyView(
        iconPath: AppAssets.iconEyeOff,
        title: l10n.noHiddenAds,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        for (final ad in hidden) ...[
          Card(
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: AppNetworkImage(
                  imageUrl: ad.image,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                ),
              ),
              title: Text(
                ad.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                [ad.categoryName, ad.productName]
                    .where((value) => value.isNotEmpty)
                    .join(' • '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: AppButton.outlined(
                label: l10n.unhideAd,
                width: 120,
                height: 40,
                isLoading: cubit.adminActionBusy,
                onPressed: cubit.adminActionBusy
                    ? null
                    : () async {
                        final done =
                            await cubit.setAdHidden(ad.adId, hidden: false);
                        if (!context.mounted) return;
                        showAppToast(
                          text: done
                              ? l10n.adUnhiddenDone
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
  }
}

class _CategoriesSection extends StatelessWidget {
  const _CategoriesSection({required this.cubit});

  final SwapCubit cubit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (cubit.adminCategoriesLoading && cubit.adminCategories.isEmpty) {
      return const AppShimmerList();
    }
    if (cubit.adminCategoriesError != null && cubit.adminCategories.isEmpty) {
      return AppErrorView(onRetry: cubit.getAdminCategoriesData);
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          l10n.adminCategoriesNote,
          style: context.textStyles.body.copyWith(color: context.colors.muted),
        ),
        Gaps.h16,
        AppButton.accent(
          label: l10n.addCategory,
          iconPath: AppAssets.iconAdd,
          isLoading: cubit.adminActionBusy,
          onPressed: cubit.adminActionBusy
              ? null
              : () => _showCategorySheet(context, cubit),
        ),
        Gaps.h16,
        for (final category in cubit.adminCategories) ...[
          _CategoryCard(cubit: cubit, category: category),
          Gaps.h12,
        ],
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.cubit, required this.category});

  final SwapCubit cubit;
  final CategoryMainModel category;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final products = cubit.adminProductsByCategory[category.cId] ?? [];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppIcon(
                  AppAssets.iconCategories,
                  color: context.colors.accent,
                ),
                Gaps.w8,
                Expanded(
                  child: Text(
                    category.nameEn.trim().isEmpty
                        ? category.name
                        : '${category.name} • ${category.nameEn}',
                    style: context.textStyles.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: l10n.renameCategory,
                  onPressed: cubit.adminActionBusy
                      ? null
                      : () => _showCategorySheet(
                            context,
                            cubit,
                            category: category,
                          ),
                  icon: AppIcon(AppAssets.iconEdit),
                ),
                IconButton(
                  tooltip: l10n.delete,
                  onPressed: cubit.adminActionBusy
                      ? null
                      : () => _confirmDeleteCategory(context, cubit, category),
                  icon: AppIcon(
                    AppAssets.iconTrash,
                    color: context.colors.error,
                  ),
                ),
              ],
            ),
            for (final product in products)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: AppIcon(
                  AppAssets.iconTag,
                  size: 20,
                  color: context.colors.secondary,
                ),
                title: Text(
                  product.nameEn.trim().isEmpty
                      ? product.name
                      : '${product.name} • ${product.nameEn}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: l10n.renameCategory,
                      onPressed: cubit.adminActionBusy
                          ? null
                          : () => _showProductSheet(
                                context,
                                cubit,
                                category: category,
                                product: product,
                              ),
                      icon: AppIcon(AppAssets.iconEdit, size: 20),
                    ),
                    IconButton(
                      tooltip: l10n.delete,
                      onPressed: cubit.adminActionBusy
                          ? null
                          : () => _confirmDeleteProduct(
                                context,
                                cubit,
                                category,
                                product,
                              ),
                      icon: AppIcon(
                        AppAssets.iconTrash,
                        size: 20,
                        color: context.colors.error,
                      ),
                    ),
                  ],
                ),
              ),
            Gaps.h8,
            AppButton.outlined(
              label: l10n.addSubCategory,
              iconPath: AppAssets.iconAdd,
              height: 42,
              isLoading: cubit.adminActionBusy,
              onPressed: cubit.adminActionBusy
                  ? null
                  : () => _showProductSheet(
                        context,
                        cubit,
                        category: category,
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showCategorySheet(
  BuildContext context,
  SwapCubit cubit, {
  CategoryMainModel? category,
}) {
  final nameController = TextEditingController(text: category?.name ?? '');
  final nameEnController = TextEditingController(text: category?.nameEn ?? '');
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      final l10n = sheetContext.l10n;
      return Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              category == null ? l10n.addCategory : l10n.renameCategory,
              style: sheetContext.textStyles.title,
            ),
            Gaps.h16,
            AppTextField(
              controller: nameController,
              labelText: l10n.categoryNameAr,
              maxLength: 80,
            ),
            Gaps.h12,
            AppTextField(
              controller: nameEnController,
              labelText: l10n.categoryNameEn,
              maxLength: 80,
            ),
            Gaps.h16,
            AppButton.accent(
              label: l10n.save,
              iconPath: AppAssets.iconCheck,
              onPressed: () async {
                final done = await cubit.saveCategory(
                  categoryId: category?.cId,
                  name: nameController.text,
                  nameEn: nameEnController.text,
                );
                if (!sheetContext.mounted) return;
                Navigator.pop(sheetContext);
                showAppToast(
                  text: done ? l10n.categorySaved : l10n.somethingWentWrong,
                  state: done ? AppToastState.success : AppToastState.error,
                );
              },
            ),
          ],
        ),
      );
    },
  ).whenComplete(() {
    nameController.dispose();
    nameEnController.dispose();
  });
}

void _showProductSheet(
  BuildContext context,
  SwapCubit cubit, {
  required CategoryMainModel category,
  ProductModel? product,
}) {
  final nameController = TextEditingController(text: product?.name ?? '');
  final nameEnController = TextEditingController(text: product?.nameEn ?? '');
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      final l10n = sheetContext.l10n;
      return Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product == null ? l10n.addSubCategory : l10n.renameCategory,
              style: sheetContext.textStyles.title,
            ),
            Gaps.h8,
            Text(
              category.name,
              style: sheetContext.textStyles.body
                  .copyWith(color: sheetContext.colors.muted),
            ),
            Gaps.h16,
            AppTextField(
              controller: nameController,
              labelText: l10n.categoryNameAr,
              maxLength: 80,
            ),
            Gaps.h12,
            AppTextField(
              controller: nameEnController,
              labelText: l10n.categoryNameEn,
              maxLength: 80,
            ),
            Gaps.h16,
            AppButton.accent(
              label: l10n.save,
              iconPath: AppAssets.iconCheck,
              onPressed: () async {
                final done = await cubit.saveProduct(
                  categoryId: category.cId,
                  productId: product?.pId,
                  name: nameController.text,
                  nameEn: nameEnController.text,
                );
                if (!sheetContext.mounted) return;
                Navigator.pop(sheetContext);
                showAppToast(
                  text: done ? l10n.categorySaved : l10n.somethingWentWrong,
                  state: done ? AppToastState.success : AppToastState.error,
                );
              },
            ),
          ],
        ),
      );
    },
  ).whenComplete(() {
    nameController.dispose();
    nameEnController.dispose();
  });
}

Future<void> _confirmDeleteCategory(
  BuildContext context,
  SwapCubit cubit,
  CategoryMainModel category,
) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.deleteCategoryConfirmTitle),
      content: Text(l10n.deleteCategoryConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(
            l10n.delete,
            style: TextStyle(color: dialogContext.colors.error),
          ),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final done = await cubit.deleteCategory(category.cId);
  if (!context.mounted) return;
  showAppToast(
    text: done ? l10n.categoryDeleted : l10n.somethingWentWrong,
    state: done ? AppToastState.success : AppToastState.error,
  );
}

Future<void> _confirmDeleteProduct(
  BuildContext context,
  SwapCubit cubit,
  CategoryMainModel category,
  ProductModel product,
) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.deleteSubCategoryConfirmTitle),
      content: Text(product.name),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(
            l10n.delete,
            style: TextStyle(color: dialogContext.colors.error),
          ),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final done = await cubit.deleteProduct(category.cId, product.pId);
  if (!context.mounted) return;
  showAppToast(
    text: done ? l10n.categoryDeleted : l10n.somethingWentWrong,
    state: done ? AppToastState.success : AppToastState.error,
  );
}
