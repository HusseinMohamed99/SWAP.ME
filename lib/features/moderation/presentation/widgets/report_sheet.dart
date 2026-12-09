import 'package:flutter/material.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/inputs/app_text_field.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/features/moderation/data/model/moderation_models.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';

/// Localized label for a stored report-reason id.
String reportReasonLabel(BuildContext context, String reason) {
  final l10n = context.l10n;
  return switch (reason) {
    ReportReasons.spam => l10n.reportReasonSpam,
    ReportReasons.fraud => l10n.reportReasonFraud,
    ReportReasons.inappropriate => l10n.reportReasonInappropriate,
    ReportReasons.wrongInfo => l10n.reportReasonWrongInfo,
    ReportReasons.harassment => l10n.reportReasonHarassment,
    _ => l10n.reportReasonOther,
  };
}

/// Bottom sheet to report an ad or a user: pick a reason, add
/// optional details, send. The confirmation is honest — a repeat
/// report about the same target is refused by the rules and says
/// so instead of pretending a new report was sent.
void showReportSheet(
  BuildContext context, {
  required String targetType,
  required String targetId,
  required String targetOwnerId,
  String targetTitle = '',
}) {
  final cubit = SwapCubit.get(context);
  String? reason;
  final detailsController = TextEditingController();
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (sheetContext, setSheetState) {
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
                Row(
                  children: [
                    AppIcon(
                      AppAssets.iconFlag,
                      color: sheetContext.colors.error,
                    ),
                    Gaps.w8,
                    Text(l10n.reportTitle,
                        style: sheetContext.textStyles.title),
                  ],
                ),
                if (targetTitle.trim().isNotEmpty) ...[
                  Gaps.h8,
                  Text(
                    targetTitle.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: sheetContext.textStyles.body
                        .copyWith(color: sheetContext.colors.muted),
                  ),
                ],
                Gaps.h16,
                Text(l10n.reportReasonLabel,
                    style: sheetContext.textStyles.title),
                Gaps.h8,
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final option in ReportReasons.all)
                      ChoiceChip(
                        label: Text(reportReasonLabel(sheetContext, option)),
                        selected: reason == option,
                        onSelected: (_) => setSheetState(() => reason = option),
                      ),
                  ],
                ),
                Gaps.h16,
                AppTextField(
                  controller: detailsController,
                  maxLines: 3,
                  maxLength: 500,
                  labelText: l10n.reportDetailsOptional,
                  hintText: l10n.reportDetailsHint,
                ),
                Gaps.h16,
                AppButton.accent(
                  iconPath: AppAssets.iconFlag,
                  label: l10n.sendReport,
                  isLoading: cubit.reportSubmitting,
                  onPressed: () async {
                    if (reason == null) {
                      showAppToast(
                        text: l10n.chooseReportReason,
                        state: AppToastState.warning,
                      );
                      return;
                    }
                    final result = await cubit.submitReport(
                      targetType: targetType,
                      targetId: targetId,
                      targetOwnerId: targetOwnerId,
                      targetTitle: targetTitle,
                      reason: reason!,
                      details: detailsController.text,
                    );
                    if (!sheetContext.mounted) return;
                    Navigator.pop(sheetContext);
                    showAppToast(
                      text: switch (result) {
                        ReportSubmitResult.sent => l10n.reportSent,
                        ReportSubmitResult.alreadyReportedOrDenied =>
                          l10n.reportAlreadySent,
                        ReportSubmitResult.failed => l10n.reportFailed,
                      },
                      state: result == ReportSubmitResult.sent
                          ? AppToastState.success
                          : AppToastState.error,
                    );
                  },
                ),
              ],
            ),
          );
        },
      );
    },
  ).whenComplete(detailsController.dispose);
}
