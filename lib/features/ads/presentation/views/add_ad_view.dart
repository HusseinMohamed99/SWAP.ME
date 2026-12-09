import 'dart:io';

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
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';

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
  final productController = TextEditingController();
  final descController = TextEditingController();

  @override
  void dispose() {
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
              state: AppToastState.success);
        }
        if (state is CreateAdsErrorState) {
          showAppToast(
              text: context.l10n.checkSomeData, state: AppToastState.error);
        }
      },
      builder: (context, state) {
        var cubit = SwapCubit.get(context);
        File? adsImage = SwapCubit.get(context).adsImagePicked;
        return Scaffold(
          backgroundColor: context.colors.background,
          appBar: AppBar(
            centerTitle: true,
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.pop(context);
                  cubit.removePostImage();
                },
                icon: AppIcon(
                  AppAssets.iconBack,
                ),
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
                    SizedBox(height: 10),
                    Container(
                      alignment: Alignment.center,
                      width: double.infinity,
                      height: 147,
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: InkWell(
                        onTap: () {
                          cubit.getAdsImage();
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (adsImage == null)
                              AppIcon(AppAssets.iconUpload,
                                  size: 56, color: context.colors.secondary),
                            if (adsImage != null)
                              CircleAvatar(
                                backgroundImage: FileImage(adsImage),
                                radius: 45,
                                backgroundColor: Colors.transparent,
                              ),
                            Text(
                              context.l10n.addPhoto,
                              style: GoogleFonts.cairo(
                                color: context.colors.muted,
                                fontWeight: FontWeight.w400,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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
                          border: Border.all(
                            color: context.colors.muted,
                          )),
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
                        },
                        initialValue: dropdownValue1,
                      ),
                    ),
                    Gaps.h16,
                    Container(
                      height: 55,
                      width: double.infinity,
                      decoration: BoxDecoration(
                          shape: BoxShape.rectangle,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: context.colors.muted,
                          )),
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
                        },
                        initialValue: dropdownValue2,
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
                    Row(
                      children: [
                        const AppDivider(
                          width: 150,
                        ),
                        AppIcon(AppAssets.iconSwap,
                            size: 32, color: context.colors.accent),
                        const AppDivider(
                          width: 150,
                        ),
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
                          border: Border.all(
                            color: context.colors.muted,
                          )),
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
                        },
                        initialValue: dropdownValue3,
                      ),
                    ),
                    Gaps.h16,
                    Container(
                      height: 55,
                      width: double.infinity,
                      decoration: BoxDecoration(
                          shape: BoxShape.rectangle,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: context.colors.muted,
                          )),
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
                        },
                        initialValue: dropdownValue4,
                      ),
                    ),
                    Gaps.h20,
                    AppButton.accent(
                      iconPath: AppAssets.iconAdd,
                      label: context.l10n.publishAd,
                      onPressed: () {
                        if (formKey.currentState?.validate() ?? false) {
                          if (cubit.adsImagePicked == null) {
                            showAppToast(
                              text: context.l10n.addAdPhotoPlease,
                              state: AppToastState.error,
                            );
                            return;
                          }
                          cubit.uploadAdsImage(
                            dateTime: DateTime.now().toString(),
                            name: productController.text,
                            desc: descController.text,
                            categoryName: dropdownValue2 ?? '',
                            productName: dropdownValue1 ?? '',
                            swapCategoryName: dropdownValue4 ?? '',
                            swapProductName: dropdownValue3 ?? '',
                          );
                          cubit.removePostImage();
                          Navigator.pop(context);
                        }
                      },
                    )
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
