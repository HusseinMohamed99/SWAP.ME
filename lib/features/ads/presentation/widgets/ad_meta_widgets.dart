import 'package:flutter/material.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/inputs/app_text_field.dart';
import 'package:swap_me/features/ads/data/ad_options.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/chat/data/model/chat_models.dart';

/// Localized label for a stored condition id ('' = unspecified).
String conditionLabel(BuildContext context, String condition) {
  final l10n = context.l10n;
  return switch (condition) {
    AdOptions.conditionNew => l10n.conditionNew,
    AdOptions.conditionUsedExcellent => l10n.conditionUsedExcellent,
    AdOptions.conditionUsedGood => l10n.conditionUsedGood,
    AdOptions.conditionUsedFair => l10n.conditionUsedFair,
    _ => l10n.conditionUnspecified,
  };
}

/// Localized label for a stored cash-difference mode, including the
/// approximate amount when one was entered.
String cashDifferenceLabel(BuildContext context, AdsModel ad) {
  final l10n = context.l10n;
  return switch (ad.cashDifferenceMode) {
    AdOptions.cashPureSwap => l10n.pureSwap,
    AdOptions.cashAllowed =>
      ad.cashDifferenceAmount != null && ad.cashDifferenceAmount! > 0
          ? l10n.approxCashDifference(_formatAmount(ad.cashDifferenceAmount!))
          : l10n.cashDifferenceAllowed,
    _ => l10n.cashDifferenceUnspecified,
  };
}

String _formatAmount(double amount) =>
    amount == amount.roundToDouble() ? '${amount.toInt()}' : '$amount';

/// "City • Area" for an ad, or the honest unspecified label for a
/// legacy ad with no city.
String adLocationLabel(BuildContext context, AdsModel ad) {
  final city = AdOptions.cityLabel(
    ad.cityId,
    Localizations.localeOf(context).languageCode,
  );
  if (city.isEmpty) return context.l10n.cityUnspecified;
  return ad.area.trim().isEmpty ? city : '$city • ${ad.area.trim()}';
}

/// Location row (pin icon + city/area) used on cards and details.
class AdLocationLine extends StatelessWidget {
  const AdLocationLine({super.key, required this.ad, this.color});

  final AdsModel ad;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effective = color ?? context.colors.muted;
    return Row(
      children: [
        AppIcon(AppAssets.iconLocation, size: 18, color: effective),
        Gaps.w4,
        Expanded(
          child: Text(
            adLocationLabel(context, ad),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.caption.copyWith(color: effective),
          ),
        ),
      ],
    );
  }
}

/// Condition + cash-difference chips row for cards and details.
class AdMetaChips extends StatelessWidget {
  const AdMetaChips({super.key, required this.ad});

  final AdsModel ad;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _chip(
          context,
          AppAssets.iconCondition,
          conditionLabel(context, ad.condition),
          context.colors.secondary,
        ),
        _chip(
          context,
          AppAssets.iconCash,
          cashDifferenceLabel(context, ad),
          context.colors.accent,
        ),
      ],
    );
  }

  Widget _chip(BuildContext context, String icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(icon, size: 14, color: color),
          Gaps.w4,
          Text(
            label,
            style: context.textStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Real per-ad stats for the owner: views, favorites, incoming swap
/// requests. Counts come from the ad document + loaded requests —
/// never placeholders.
class AdStatsRow extends StatelessWidget {
  const AdStatsRow({
    super.key,
    required this.ad,
    required this.incomingRequestsCount,
  });

  final AdsModel ad;
  final int incomingRequestsCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _stat(
            context,
            AppAssets.iconEye,
            '${ad.viewsCount}',
            l10n.viewsLabel,
          ),
        ),
        Expanded(
          child: _stat(
            context,
            AppAssets.iconHeart,
            '${ad.favoritesCount}',
            l10n.favoritesCountLabel,
          ),
        ),
        Expanded(
          child: _stat(
            context,
            AppAssets.iconSwap,
            '$incomingRequestsCount',
            l10n.requestsLabel,
          ),
        ),
      ],
    );
  }

  Widget _stat(BuildContext context, String icon, String value, String label) {
    return Column(
      children: [
        AppIcon(icon, size: 22, color: context.colors.accent),
        Gaps.h4,
        Text(
          value,
          style: context.textStyles.title.copyWith(
            color: context.colors.onSurface,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textStyles.caption.copyWith(
            color: context.colors.muted,
          ),
        ),
      ],
    );
  }
}

/// Mutable holder for the phase B form section, shared by add/edit.
class AdMetaSelection {
  AdMetaSelection({
    this.cityId,
    this.area = '',
    this.condition,
    this.cashDifferenceMode = AdOptions.cashPureSwap,
    this.cashAmountText = '',
    this.coordinatesText = '',
  });

  factory AdMetaSelection.fromAd(AdsModel ad) {
    return AdMetaSelection(
      cityId: AdOptions.isValidCityId(ad.cityId) ? ad.cityId : null,
      area: ad.area,
      condition: AdOptions.isValidCondition(ad.condition) ? ad.condition : null,
      cashDifferenceMode:
          AdOptions.isValidCashDifferenceMode(ad.cashDifferenceMode)
              ? ad.cashDifferenceMode
              : AdOptions.cashPureSwap,
      cashAmountText: ad.cashDifferenceAmount == null
          ? ''
          : _formatAmount(ad.cashDifferenceAmount!),
      coordinatesText:
          ad.hasCoordinates ? '${ad.latitude}, ${ad.longitude}' : '',
    );
  }

  String? cityId;
  String area;
  String? condition;
  String cashDifferenceMode;
  String cashAmountText;
  String coordinatesText;

  /// Parsed approximate amount, only when cash is allowed.
  double? get cashAmount {
    if (cashDifferenceMode != AdOptions.cashAllowed) return null;
    final value = double.tryParse(cashAmountText.trim());
    return (value != null && value > 0) ? value : null;
  }

  /// Parsed hand-entered coordinates, or null when left empty.
  (double, double)? get coordinates =>
      ChatMessageModel.parseCoordinatePair(coordinatesText.trim());
}

/// City/area/condition/cash-difference/coordinate fields for the
/// add-ad and edit-ad forms. City and condition are required; area,
/// cash amount and coordinates are optional.
class AdMetaFormFields extends StatefulWidget {
  const AdMetaFormFields({super.key, required this.selection, this.onChanged});

  final AdMetaSelection selection;

  /// Called after any selection change (add-ad draft autosave).
  final VoidCallback? onChanged;

  @override
  State<AdMetaFormFields> createState() => _AdMetaFormFieldsState();
}

class _AdMetaFormFieldsState extends State<AdMetaFormFields> {
  late final TextEditingController _areaController;
  late final TextEditingController _amountController;
  late final TextEditingController _coordinatesController;

  @override
  void initState() {
    super.initState();
    _areaController = TextEditingController(text: widget.selection.area);
    _amountController = TextEditingController(
      text: widget.selection.cashAmountText,
    );
    _coordinatesController = TextEditingController(
      text: widget.selection.coordinatesText,
    );
  }

  @override
  void dispose() {
    _areaController.dispose();
    _amountController.dispose();
    _coordinatesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selection = widget.selection;
    final languageCode = Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, AppAssets.iconLocation, l10n.locationLabel),
        Gaps.h12,
        _dropdown(
          context,
          hint: l10n.chooseCity,
          value: selection.cityId,
          items: [
            for (final city in AdOptions.cities)
              (city.id, languageCode == 'ar' ? city.nameAr : city.nameEn),
          ],
          onChanged: (value) {
            setState(() => selection.cityId = value);
            widget.onChanged?.call();
          },
        ),
        Gaps.h12,
        AppTextField(
          controller: _areaController,
          hintText: l10n.areaHint,
          labelText: l10n.areaOptional,
          maxLength: 80,
          onChanged: (value) {
            selection.area = value;
            widget.onChanged?.call();
          },
        ),
        Gaps.h8,
        AppTextField(
          controller: _coordinatesController,
          hintText: l10n.coordinatesHint,
          labelText: l10n.coordinatesOptional,
          keyboardType: TextInputType.text,
          validator: (value) {
            final text = value?.trim() ?? '';
            if (text.isEmpty) return null;
            return ChatMessageModel.parseCoordinatePair(text) == null
                ? l10n.coordinatesInvalid
                : null;
          },
          onChanged: (value) {
            selection.coordinatesText = value;
            widget.onChanged?.call();
          },
        ),
        Gaps.h16,
        _sectionTitle(context, AppAssets.iconCondition, l10n.itemCondition),
        Gaps.h12,
        _dropdown(
          context,
          hint: l10n.chooseCondition,
          value: selection.condition,
          items: [
            for (final condition in AdOptions.conditions)
              (condition, conditionLabel(context, condition)),
          ],
          onChanged: (value) {
            setState(() => selection.condition = value);
            widget.onChanged?.call();
          },
        ),
        Gaps.h16,
        _sectionTitle(context, AppAssets.iconCash, l10n.cashDifference),
        Gaps.h12,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final mode in AdOptions.cashDifferenceModes)
              ChoiceChip(
                label: Text(
                  mode == AdOptions.cashPureSwap
                      ? l10n.pureSwap
                      : l10n.cashDifferenceAllowed,
                ),
                selected: selection.cashDifferenceMode == mode,
                onSelected: (_) {
                  setState(() => selection.cashDifferenceMode = mode);
                  widget.onChanged?.call();
                },
                selectedColor: context.colors.primary,
                backgroundColor: context.colors.surface,
                labelStyle: TextStyle(
                  color: selection.cashDifferenceMode == mode
                      ? context.colors.onPrimary
                      : context.colors.onSurface,
                ),
                side: BorderSide(
                  color: selection.cashDifferenceMode == mode
                      ? context.colors.primary
                      : context.colors.border,
                ),
                showCheckmark: false,
              ),
          ],
        ),
        if (selection.cashDifferenceMode == AdOptions.cashAllowed) ...[
          Gaps.h12,
          AppTextField(
            controller: _amountController,
            hintText: l10n.cashDifferenceAmountHint,
            labelText: l10n.cashDifferenceAmountOptional,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return null;
              final amount = double.tryParse(text);
              return (amount == null || amount <= 0)
                  ? l10n.cashAmountInvalid
                  : null;
            },
            onChanged: (value) {
              selection.cashAmountText = value;
              widget.onChanged?.call();
            },
          ),
        ],
      ],
    );
  }

  Widget _sectionTitle(BuildContext context, String icon, String title) {
    return Row(
      children: [
        AppIcon(icon, size: 20, color: context.colors.accent),
        Gaps.w8,
        Text(title, style: context.textStyles.title),
      ],
    );
  }

  Widget _dropdown(
    BuildContext context, {
    required String hint,
    required String? value,
    required List<(String, String)> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 55,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colors.muted),
      ),
      alignment: Alignment.center,
      child: DropdownButtonFormField<String>(
        validator: (selected) =>
            selected == null ? context.l10n.enterField : null,
        isExpanded: true,
        iconSize: 20,
        hint: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            hint,
            style: context.textStyles.body.copyWith(
              color: context.colors.muted,
            ),
          ),
        ),
        icon: AppIcon(AppAssets.iconChevronDown),
        items: items
            .map(
              (item) => DropdownMenuItem(
                value: item.$1,
                child: Center(child: Text(item.$2)),
              ),
            )
            .toList(),
        onChanged: onChanged,
        initialValue: value,
      ),
    );
  }
}
