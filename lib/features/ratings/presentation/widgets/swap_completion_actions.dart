import 'package:flutter/material.dart';
import 'package:swap_me/core/auth/app_session.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/features/ratings/presentation/widgets/rate_swap_sheet.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/swap_requests/data/model/swap_request_model.dart';

/// Completion + rating actions for an accepted/completed swap,
/// shared by the swap-request card and the chat screen:
///
/// - accepted, I have not confirmed: "تمت المقايضة" button (with a
///   confirmation dialog), noting when the other side already did;
/// - accepted, I confirmed: waiting-for-the-other-side note;
/// - completed, not rated yet: rate button;
/// - completed and rated: thanks note.
///
/// Renders nothing for pending/rejected/cancelled requests.
class SwapCompletionActions extends StatelessWidget {
  const SwapCompletionActions({super.key, required this.request});

  final SwapRequestModel request;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = SwapCubit.get(context);
    final uid = AppSession.userId;
    if (!request.isParty(uid)) return const SizedBox.shrink();

    if (request.isCompleted) {
      final alreadyRated = cubit.ratedRequestIds.contains(request.id);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Note(
            iconPath: AppAssets.iconCheck,
            text: l10n.swapCompleted,
            color: context.colors.success,
          ),
          Gaps.h8,
          if (alreadyRated)
            _Note(
              iconPath: AppAssets.iconStarFilled,
              text: l10n.alreadyRated,
              color: context.colors.accent,
            )
          else
            AppButton.accent(
              label: l10n.rateSwap,
              iconPath: AppAssets.iconStar,
              onPressed: () => showRateSwapSheet(context, request),
            ),
        ],
      );
    }

    if (!request.isAccepted) return const SizedBox.shrink();

    if (request.confirmedBy(uid)) {
      return _Note(
        iconPath: AppAssets.iconClock,
        text: l10n.youConfirmedWaiting,
        color: context.colors.warning,
      );
    }

    final confirming = cubit.confirmingRequestId == request.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (request.confirmedBy(request.otherPartyId(uid))) ...[
          _Note(
            iconPath: AppAssets.iconCheck,
            text: l10n.otherConfirmedWaitingYou,
            color: context.colors.success,
          ),
          Gaps.h8,
        ],
        AppButton.primary(
          label: l10n.confirmSwapDone,
          iconPath: AppAssets.iconCheck,
          isLoading: confirming,
          onPressed: confirming ? null : () => _confirm(context),
        ),
      ],
    );
  }

  Future<void> _confirm(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = SwapCubit.get(context);
    final agreed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmSwapDoneTitle),
        content: Text(l10n.confirmSwapDoneBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.confirmSwapDone),
          ),
        ],
      ),
    );
    if (agreed != true || !context.mounted) return;
    final ok = await cubit.confirmSwapCompletion(request);
    if (!context.mounted) return;
    showAppToast(
      text: ok ? l10n.swapCompleted : l10n.swapConfirmFailed,
      state: ok ? AppToastState.success : AppToastState.error,
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({
    required this.iconPath,
    required this.text,
    required this.color,
  });

  final String iconPath;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          AppIcon(iconPath, size: 20, color: color),
          Gaps.w8,
          Expanded(
            child: Text(
              text,
              style: context.textStyles.body.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
