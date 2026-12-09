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
import 'package:swap_me/features/ratings/data/model/rating_models.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/swap_requests/data/model/swap_request_model.dart';

/// Star row (1–5) in the custom flat icon language. Tappable when
/// [onChanged] is given, display-only otherwise.
class StarRatingRow extends StatelessWidget {
  const StarRatingRow({
    super.key,
    required this.stars,
    this.onChanged,
    this.size = 36,
  });

  /// Selected/displayed stars; may be fractional for averages
  /// (rounded to the nearest filled star for display).
  final double stars;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var value = 1; value <= RatingModel.maxStars; value++)
          InkWell(
            onTap: onChanged == null ? null : () => onChanged!(value),
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: AppIcon(
                value <= stars.round()
                    ? AppAssets.iconStarFilled
                    : AppAssets.iconStar,
                size: size,
                color: value <= stars.round()
                    ? context.colors.accent
                    : context.colors.muted,
              ),
            ),
          ),
      ],
    );
  }
}

/// Bottom sheet to rate the other party of a completed swap once:
/// 1–5 stars plus an optional comment.
Future<void> showRateSwapSheet(
  BuildContext context,
  SwapRequestModel request,
) {
  final cubit = SwapCubit.get(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => _RateSwapSheet(
      request: request,
      cubit: cubit,
    ),
  );
}

class _RateSwapSheet extends StatefulWidget {
  const _RateSwapSheet({required this.request, required this.cubit});

  final SwapRequestModel request;
  final SwapCubit cubit;

  @override
  State<_RateSwapSheet> createState() => _RateSwapSheetState();
}

class _RateSwapSheetState extends State<_RateSwapSheet> {
  int _stars = 0;
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    if (_stars == 0) {
      showAppToast(text: l10n.chooseStars, state: AppToastState.error);
      return;
    }
    final ok = await widget.cubit.submitRating(
      widget.request,
      stars: _stars,
      comment: _commentController.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      showAppToast(text: l10n.ratingSent, state: AppToastState.success);
    } else {
      showAppToast(text: l10n.ratingFailed, state: AppToastState.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.rateOtherParty,
            textAlign: TextAlign.center,
            style: context.textStyles.headline,
          ),
          Gaps.h8,
          Text(
            '${widget.request.senderAdName} ⇄ '
            '${widget.request.receiverAdName}',
            textAlign: TextAlign.center,
            style:
                context.textStyles.body.copyWith(color: context.colors.muted),
          ),
          Gaps.h16,
          Center(
            child: StarRatingRow(
              stars: _stars.toDouble(),
              size: 44,
              onChanged: (value) => setState(() => _stars = value),
            ),
          ),
          Gaps.h16,
          AppTextField(
            controller: _commentController,
            hintText: l10n.ratingCommentHint,
            maxLines: 3,
            maxLength: RatingModel.maxCommentLength,
          ),
          Gaps.h16,
          AppButton.accent(
            label: l10n.submitRating,
            iconPath: AppAssets.iconStarFilled,
            isLoading: widget.cubit.ratingSubmitting,
            onPressed: widget.cubit.ratingSubmitting ? null : _submit,
          ),
        ],
      ),
    );
  }
}
