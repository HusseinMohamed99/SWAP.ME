import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/widgets/app_divider.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/widgets/inputs/app_text_field.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/network/cloudinary_image_service.dart';
import 'package:swap_me/features/ads/data/ad_lifecycle.dart';
import 'package:swap_me/features/ads/data/ad_options.dart';
import 'package:swap_me/features/ads/data/model/ad_image_item.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_images_editor.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_meta_widgets.dart';

class AddAdView extends StatefulWidget {
  const AddAdView({super.key});
  static const String routeName = AppPaths.addAd;

  @override
  State<AddAdView> createState() => _AddAdViewState();
}

class _AddAdViewState extends State<AddAdView> {
  // dropdownValue1/3 pick a product (الفئة), dropdownValue2/4 pick a
  // category (القسم); 3 and 4 are the swap target the user wants.
  String? dropdownValue1;
  String? dropdownValue2;
  String? dropdownValue3;
  String? dropdownValue4;

  final formKey = GlobalKey<FormState>();
  List<AdImageItem> _imageItems = [];
  bool _publishing = false;
  final AdMetaSelection _meta = AdMetaSelection();
  final productController = TextEditingController();
  final descController = TextEditingController();
  bool _draftRestored = false;
  bool _draftLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_draftLoaded) return;
    _draftLoaded = true;
    // Restore the local draft (text + selections; photos are not
    // drafted) and tell the user it happened.
    final draft = SwapCubit.get(context).adDraft;
    if (draft != null) {
      _draftRestored = true;
      productController.text = draft.name;
      descController.text = draft.desc;
      dropdownValue1 = draft.productName.isEmpty ? null : draft.productName;
      dropdownValue2 = draft.categoryName.isEmpty ? null : draft.categoryName;
      dropdownValue3 =
          draft.swapProductName.isEmpty ? null : draft.swapProductName;
      dropdownValue4 =
          draft.swapCategoryName.isEmpty ? null : draft.swapCategoryName;
      _meta.cityId =
          AdOptions.isValidCityId(draft.cityId) ? draft.cityId : null;
      _meta.area = draft.area;
      _meta.condition =
          AdOptions.isValidCondition(draft.condition) ? draft.condition : null;
      if (AdOptions.isValidCashDifferenceMode(draft.cashDifferenceMode)) {
        _meta.cashDifferenceMode = draft.cashDifferenceMode;
      }
      _meta.cashAmountText = draft.cashAmountText;
      _meta.coordinatesText = draft.coordinatesText;
    }
    productController.addListener(_saveDraft);
    descController.addListener(_saveDraft);
  }

  void _saveDraft() {
    if (!mounted) return;
    SwapCubit.get(context).saveAdDraft(
      AdDraft(
        name: productController.text,
        desc: descController.text,
        productName: dropdownValue1 ?? '',
        categoryName: dropdownValue2 ?? '',
        swapProductName: dropdownValue3 ?? '',
        swapCategoryName: dropdownValue4 ?? '',
        cityId: _meta.cityId ?? '',
        area: _meta.area,
        condition: _meta.condition ?? '',
        cashDifferenceMode: _meta.cashDifferenceMode,
        cashAmountText: _meta.cashAmountText,
        coordinatesText: _meta.coordinatesText,
      ),
    );
  }

  /// A restored dropdown value is only shown once its item has
  /// loaded; until then the field stays empty instead of crashing
  /// on a value with no matching item.
  String? _validDropdownValue(String? value, Iterable<String> names) =>
      value != null && names.contains(value) ? value : null;

  @override
  void dispose() {
    productController.removeListener(_saveDraft);
    descController.removeListener(_saveDraft);
    productController.dispose();
    descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SwapCubit, SwapStates>(
      listener: (context, state) {
        if (state is CreateAdsSuccessState) {
          showAppToast(
            text: context.l10n.adCreatedSuccess,
            state: AppToastState.success,
          );
          Navigator.pop(context);
        }
        if (state is CreateAdsErrorState) {
          // Phase C spam caps get their own clear message.
          showAppToast(
            text: switch (state.error) {
              'spam_active_limit' => context.l10n.spamActiveLimit,
              'spam_daily_limit' => context.l10n.spamDailyLimit,
              _ => context.l10n.photoUploadFailed,
            },
            state: AppToastState.error,
          );
        }
      },
      builder: (context, state) {
        var cubit = SwapCubit.get(context);
        return Scaffold(
          backgroundColor: context.colors.background,
          appBar: AppBar(
            centerTitle: true,
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                onPressed: _publishing
                    ? null
                    : () {
                        Navigator.pop(context);
                      },
                icon: AppIcon(AppAssets.iconBack),
              ),
            ],
            title: Text(
              context.l10n.postYourAd,
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.enterProductData,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    if (_draftRestored) ...[
                      SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color:
                              context.colors.secondary.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            AppIcon(
                              AppAssets.iconCheck,
                              color: context.colors.secondary,
                            ),
                            Gaps.w8,
                            Expanded(
                              child: Text(
                                context.l10n.draftRestored,
                                style: context.textStyles.body,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: 10),
                    AdImagesEditor(
                      items: _imageItems,
                      enabled: !_publishing,
                      onChanged: (items) => setState(() => _imageItems = items),
                      onAdd: () async {
                        final picked = await cubit.pickAdImages(
                          CloudinaryImageService.maxImagesPerAd -
                              _imageItems.length,
                        );
                        if (!mounted || picked.isEmpty) return;
                        setState(() {
                          _imageItems = AdImageItem.capped([
                            ..._imageItems,
                            ...picked.map(AdImageItem.picked),
                          ], CloudinaryImageService.maxImagesPerAd);
                        });
                      },
                    ),
                    if (cubit.adImagesUploading) ...[
                      Gaps.h12,
                      LinearProgressIndicator(
                        value: cubit.imagesUploadTotal == 0
                            ? null
                            : cubit.imagesUploadedCount /
                                cubit.imagesUploadTotal,
                        color: context.colors.accent,
                      ),
                      Gaps.h4,
                      Text(
                        context.l10n.uploadingPhotos(
                          cubit.imagesUploadedCount,
                          cubit.imagesUploadTotal,
                        ),
                        style: GoogleFonts.cairo(
                          color: context.colors.muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    Gaps.h16,
                    AppTextField(
                      controller: productController,
                      keyboardType: TextInputType.text,
                      validator: (String? value) {
                        if (value == null || value.isEmpty) {
                          return context.l10n.enterProductName;
                        }
                        return null;
                      },
                      hintText: context.l10n.productName,
                    ),
                    Gaps.h16,
                    Container(
                      height: 55,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        shape: BoxShape.rectangle,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: context.colors.muted),
                      ),
                      alignment: Alignment.center,
                      child: DropdownButtonFormField<String>(
                        validator: (value) =>
                            value == null ? context.l10n.enterField : null,
                        isExpanded: true,
                        iconSize: 20,
                        hint: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            context.l10n.chooseCategory,
                            style: GoogleFonts.cairo(
                              locale: const Locale('en'),
                              color: context.colors.muted,
                              height: 1,
                              fontSize: 17,
                            ),
                          ),
                        ),
                        icon: AppIcon(AppAssets.iconChevronDown),
                        items: cubit.newProduct.map((e) {
                          return DropdownMenuItem(
                            value: e.name,
                            child: Center(
                              child: Text(
                                e.name,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            dropdownValue1 = newValue;
                          });
                          _saveDraft();
                        },
                        initialValue: _validDropdownValue(
                          dropdownValue1,
                          cubit.newProduct.map((e) => e.name),
                        ),
                      ),
                    ),
                    Gaps.h16,
                    Container(
                      height: 55,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        shape: BoxShape.rectangle,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: context.colors.muted),
                      ),
                      alignment: Alignment.center,
                      child: DropdownButtonFormField<String>(
                        validator: (value) =>
                            value == null ? context.l10n.enterField : null,
                        isExpanded: true,
                        iconSize: 20,
                        hint: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            context.l10n.chooseSection,
                            style: GoogleFonts.cairo(
                              color: context.colors.muted,
                              fontSize: 17,
                              height: 1,
                              locale: const Locale('en'),
                            ),
                          ),
                        ),
                        icon: AppIcon(AppAssets.iconChevronDown),
                        items: cubit.category.map((e) {
                          return DropdownMenuItem(
                            value: e.name,
                            child: Center(
                              child: Text(
                                e.name,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            dropdownValue2 = newValue;
                          });
                          _saveDraft();
                        },
                        initialValue: _validDropdownValue(
                          dropdownValue2,
                          cubit.category.map((e) => e.name),
                        ),
                      ),
                    ),
                    Gaps.h16,
                    AppTextField(
                      maxLines: 4,
                      controller: descController,
                      keyboardType: TextInputType.text,
                      validator: (String? value) {
                        if (value == null || value.isEmpty) {
                          return context.l10n.enterDescription;
                        }
                        return null;
                      },
                      hintText: context.l10n.description,
                    ),
                    Gaps.h16,
                    AdMetaFormFields(selection: _meta, onChanged: _saveDraft),
                    Gaps.h16,
                    Row(
                      children: [
                        const AppDivider(width: 150),
                        AppIcon(
                          AppAssets.iconSwap,
                          size: 32,
                          color: context.colors.accent,
                        ),
                        const AppDivider(width: 150),
                      ],
                    ),
                    Text(
                      context.l10n.enterSwapProductData,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Gaps.h16,
                    Container(
                      height: 55,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        shape: BoxShape.rectangle,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: context.colors.muted),
                      ),
                      alignment: Alignment.center,
                      child: DropdownButtonFormField<String>(
                        validator: (value) =>
                            value == null ? context.l10n.enterField : null,
                        isExpanded: true,
                        iconSize: 20,
                        hint: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            context.l10n.chooseSwapCategory,
                            style: GoogleFonts.cairo(
                              color: context.colors.muted,
                              height: 1,
                              locale: const Locale('en'),
                              fontSize: 17,
                            ),
                          ),
                        ),
                        icon: AppIcon(AppAssets.iconChevronDown),
                        items: cubit.newProduct.map((e) {
                          return DropdownMenuItem(
                            value: e.name,
                            child: Center(
                              child: Text(
                                e.name,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            dropdownValue3 = newValue;
                          });
                          _saveDraft();
                        },
                        initialValue: _validDropdownValue(
                          dropdownValue3,
                          cubit.newProduct.map((e) => e.name),
                        ),
                      ),
                    ),
                    Gaps.h16,
                    Container(
                      height: 55,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        shape: BoxShape.rectangle,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: context.colors.muted),
                      ),
                      alignment: Alignment.center,
                      child: DropdownButtonFormField<String>(
                        validator: (value) =>
                            value == null ? context.l10n.enterField : null,
                        isExpanded: true,
                        iconSize: 20,
                        hint: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            context.l10n.chooseSection,
                            style: GoogleFonts.cairo(
                              color: context.colors.muted,
                              height: 1,
                              locale: const Locale('en'),
                              fontSize: 17,
                            ),
                          ),
                        ),
                        icon: AppIcon(AppAssets.iconChevronDown),
                        items: cubit.category.map((e) {
                          return DropdownMenuItem(
                            value: e.name,
                            child: Center(
                              child: Text(
                                e.name,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            dropdownValue4 = newValue;
                          });
                          _saveDraft();
                        },
                        initialValue: _validDropdownValue(
                          dropdownValue4,
                          cubit.category.map((e) => e.name),
                        ),
                      ),
                    ),
                    Gaps.h20,
                    AppButton.accent(
                      iconPath: AppAssets.iconAdd,
                      label: context.l10n.publishAd,
                      isLoading: _publishing,
                      onPressed: _publishing
                          ? null
                          : () async {
                              if (!(formKey.currentState?.validate() ??
                                  false)) {
                                return;
                              }
                              if (_imageItems.isEmpty) {
                                showAppToast(
                                  text: context.l10n.addAdPhotoPlease,
                                  state: AppToastState.error,
                                );
                                return;
                              }
                              setState(() => _publishing = true);
                              final published = await cubit.publishAd(
                                dateTime: DateTime.now().toString(),
                                name: productController.text,
                                desc: descController.text,
                                categoryName: dropdownValue2 ?? '',
                                productName: dropdownValue1 ?? '',
                                swapCategoryName: dropdownValue4 ?? '',
                                swapProductName: dropdownValue3 ?? '',
                                imageItems: _imageItems,
                                cityId: _meta.cityId ?? '',
                                area: _meta.area,
                                latitude: _meta.coordinates?.$1,
                                longitude: _meta.coordinates?.$2,
                                condition: _meta.condition ?? '',
                                cashDifferenceMode: _meta.cashDifferenceMode,
                                cashDifferenceAmount: _meta.cashAmount,
                              );
                              if (!mounted) return;
                              // On failure stay here with the photos
                              // intact so the user can retry; success
                              // pops via the listener above.
                              if (!published) {
                                setState(() => _publishing = false);
                              }
                            },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
