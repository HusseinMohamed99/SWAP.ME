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
import 'package:swap_me/core/widgets/inputs/app_text_field.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/core/network/cloudinary_image_service.dart';
import 'package:swap_me/features/ads/data/model/ad_image_item.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_images_editor.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_meta_widgets.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';

/// Edit one of my ads: texts, category/product, swap target and
/// photos (add/remove/reorder; new photos upload to Cloudinary).
/// The ad arrives as route arguments.
class EditAdView extends StatefulWidget {
  const EditAdView({super.key});
  static const String routeName = AppPaths.editAd;

  @override
  State<EditAdView> createState() => _EditAdViewState();
}

class _EditAdViewState extends State<EditAdView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  AdsModel? _ad;
  String? _productName;
  String? _categoryName;
  String? _swapProductName;
  String? _swapCategoryName;
  bool _initialized = false;
  List<AdImageItem> _imageItems = [];
  AdMetaSelection _meta = AdMetaSelection();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _ad = ModalRoute.of(context)?.settings.arguments as AdsModel?;
    final ad = _ad;
    if (ad != null) {
      _nameController.text = ad.name;
      _descController.text = ad.desc;
      _productName = ad.productName;
      _categoryName = ad.categoryName;
      _swapProductName = ad.swapProductName;
      _swapCategoryName = ad.swapCategoryName;
      _imageItems = ad.allImages.map(AdImageItem.existing).toList();
      _meta = AdMetaSelection.fromAd(ad);
    }
    final cubit = SwapCubit.get(context);
    if (cubit.category.isEmpty) cubit.getCategoryData();
    if (cubit.newProduct.isEmpty) cubit.getDataPro();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ad = _ad;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(l10n.editAd, style: context.textStyles.title),
      ),
      body: ad == null
          ? Center(child: Text(l10n.noData))
          : BlocConsumer<SwapCubit, SwapStates>(
              listener: (context, state) {
                if (state is UpdateAdSuccessState) {
                  showAppToast(
                    text: l10n.adUpdated,
                    state: AppToastState.success,
                  );
                  Navigator.pop(context);
                }
                if (state is UpdateAdErrorState) {
                  showAppToast(
                    text: l10n.photoUploadFailed,
                    state: AppToastState.error,
                  );
                }
              },
              builder: (context, state) {
                final cubit = SwapCubit.get(context);
                final products =
                    cubit.newProduct.map((e) => e.name).toSet().toList();
                final categories =
                    cubit.category.map((e) => e.name).toSet().toList();
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AdImagesEditor(
                          items: _imageItems,
                          enabled: !cubit.adSaving,
                          onChanged: (items) =>
                              setState(() => _imageItems = items),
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
                            l10n.uploadingPhotos(
                              cubit.imagesUploadedCount,
                              cubit.imagesUploadTotal,
                            ),
                            style: context.textStyles.caption.copyWith(
                              color: context.colors.muted,
                            ),
                          ),
                        ],
                        Gaps.h16,
                        AppTextField(
                          controller: _nameController,
                          hintText: l10n.productName,
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                                  ? l10n.enterProductName
                                  : null,
                        ),
                        Gaps.h16,
                        _dropdown(
                          hint: l10n.chooseCategory,
                          value: _productName,
                          items: products,
                          onChanged: (value) =>
                              setState(() => _productName = value),
                        ),
                        Gaps.h16,
                        _dropdown(
                          hint: l10n.chooseSection,
                          value: _categoryName,
                          items: categories,
                          onChanged: (value) =>
                              setState(() => _categoryName = value),
                        ),
                        Gaps.h16,
                        AppTextField(
                          controller: _descController,
                          maxLines: 4,
                          hintText: l10n.description,
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                                  ? l10n.enterDescription
                                  : null,
                        ),
                        Gaps.h16,
                        AdMetaFormFields(selection: _meta),
                        Gaps.h20,
                        Text(
                          l10n.enterSwapProductData,
                          style: context.textStyles.title,
                        ),
                        Gaps.h16,
                        _dropdown(
                          hint: l10n.chooseSwapCategory,
                          value: _swapProductName,
                          items: products,
                          onChanged: (value) =>
                              setState(() => _swapProductName = value),
                        ),
                        Gaps.h16,
                        _dropdown(
                          hint: l10n.chooseSection,
                          value: _swapCategoryName,
                          items: categories,
                          onChanged: (value) =>
                              setState(() => _swapCategoryName = value),
                        ),
                        Gaps.h20,
                        AppButton.accent(
                          iconPath: AppAssets.iconCheck,
                          label: l10n.save,
                          isLoading: cubit.adSaving,
                          onPressed: cubit.adSaving
                              ? null
                              : () {
                                  if (_imageItems.isEmpty) {
                                    showAppToast(
                                      text: l10n.addAdPhotoPlease,
                                      state: AppToastState.error,
                                    );
                                    return;
                                  }
                                  if (_formKey.currentState?.validate() ??
                                      false) {
                                    cubit.updateAd(
                                      imageItems: _imageItems,
                                      ad: ad,
                                      name: _nameController.text,
                                      desc: _descController.text,
                                      categoryName: _categoryName ?? '',
                                      productName: _productName ?? '',
                                      swapCategoryName: _swapCategoryName ?? '',
                                      swapProductName: _swapProductName ?? '',
                                      cityId: _meta.cityId ?? '',
                                      area: _meta.area,
                                      latitude: _meta.coordinates?.$1,
                                      longitude: _meta.coordinates?.$2,
                                      condition: _meta.condition ?? '',
                                      cashDifferenceMode:
                                          _meta.cashDifferenceMode,
                                      cashDifferenceAmount: _meta.cashAmount,
                                    );
                                  }
                                },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _dropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    // Keep the ad's current value selectable even before the
    // category/product lists finish loading.
    final options = <String>{
      if (value != null && value.isNotEmpty) value,
      ...items,
    }.toList();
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
        items: options
            .map(
              (name) => DropdownMenuItem(
                value: name,
                child: Center(child: Text(name)),
              ),
            )
            .toList(),
        onChanged: onChanged,
        initialValue: (value == null || value.isEmpty) ? null : value,
      ),
    );
  }
}
