import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:swap_me/features/auth/presentation/views/email_verify_view.dart';
import 'package:swap_me/features/auth/presentation/views/sign_in_view.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/routing/app_router.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/widgets/inputs/app_text_field.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/core/helpers/constants/app_constants.dart';
import 'package:swap_me/features/auth/presentation/controller/sign_up_cubit.dart';
import 'package:swap_me/features/auth/presentation/controller/sign_up_state.dart';
import 'package:swap_me/core/caching/caching_helper.dart';
import 'package:swap_me/core/auth/app_session.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';

class SignUpView extends StatelessWidget {
  const SignUpView({super.key});
  static const String routeName = 'signUp';

  @override
  Widget build(BuildContext context) {
    var formKey = GlobalKey<FormState>();
    var firstnameController = TextEditingController();
    var lastnameController = TextEditingController();
    var emailController = TextEditingController();
    var passwordController = TextEditingController();
    var confirmPasswordController = TextEditingController();
    var phoneController = TextEditingController();
    var dateTimeController = TextEditingController();
    return BlocProvider(
      create: (BuildContext context) => SignUpCubit(),
      child: BlocConsumer<SignUpCubit, SignUpStates>(
        listener: (context, state) {
          if (state is UserCreateSuccessState) {
            showAppToast(
              text: context.l10n.signUpSuccess,
              state: AppToastState.success,
            );
            CachingHelper.saveString(AppConstants.userIdCacheKey, state.uid)
                .then((value) {
              AppSession.userId = state.uid;
              Navigator.pushReplacementNamed(
                  context, EmailVerifyView.routeName);
            });
          } else if (state is SignUpErrorState) {
            showAppToast(
              text: state.error,
              state: AppToastState.error,
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              toolbarHeight: 30,
              actions: [
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: AppIcon(
                    AppAssets.iconBack,
                  ),
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(20.0),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        context.l10n.signUp,
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      SizedBox(height: 15),
                      Text(
                        context.l10n.joinBaddilha,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Gaps.h20,
                      AppTextField(
                        controller: firstnameController,
                        keyboardType: TextInputType.name,
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return context.l10n.enterFirstName;
                          }
                          return null;
                        },
                        hintText: context.l10n.firstName,
                        suffixIconPath: AppAssets.iconPerson,
                        onSuffixPressed: () {},
                      ),
                      SizedBox(height: 26),
                      AppTextField(
                        controller: lastnameController,
                        keyboardType: TextInputType.name,
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return context.l10n.enterLastName;
                          }
                          return null;
                        },
                        hintText: context.l10n.lastName,
                        suffixIconPath: AppAssets.iconPerson,
                      ),
                      SizedBox(height: 26),
                      AppTextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return context.l10n.enterEmail;
                          }
                          return null;
                        },
                        hintText: context.l10n.email,
                        suffixIconPath: AppAssets.iconMail,
                        onSuffixPressed: () {},
                      ),
                      SizedBox(height: 26),
                      AppTextField(
                        controller: passwordController,
                        keyboardType: TextInputType.visiblePassword,
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return context.l10n.enterPassword;
                          } else if (passwordController.text.trim() !=
                              confirmPasswordController.text.trim()) {
                            return context.l10n.passwordMismatch;
                          }

                          return null;
                        },
                        suffixIconPath: SignUpCubit.get(context).isPassword
                            ? AppAssets.iconEye
                            : AppAssets.iconEyeOff,
                        obscureText: SignUpCubit.get(context).isPassword,
                        onSuffixPressed: () {
                          SignUpCubit.get(context).showPassword();
                        },
                        hintText: context.l10n.password,
                      ),
                      SizedBox(height: 26),
                      AppTextField(
                        controller: confirmPasswordController,
                        keyboardType: TextInputType.visiblePassword,
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return context.l10n.confirmPassword;
                          } else if (passwordController.text.trim() !=
                              confirmPasswordController.text.trim()) {
                            return context.l10n.passwordMismatch;
                          }

                          return null;
                        },
                        suffixIconPath: SignUpCubit.get(context).isPassword
                            ? AppAssets.iconEye
                            : AppAssets.iconEyeOff,
                        obscureText: SignUpCubit.get(context).isPassword,
                        onSuffixPressed: () {
                          SignUpCubit.get(context).showPassword();
                        },
                        hintText: context.l10n.confirmPassword,
                      ),
                      SizedBox(height: 26),
                      AppTextField(
                        controller: dateTimeController,
                        keyboardType: TextInputType.datetime,
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return context.l10n.enterBirthDate;
                          }
                          return null;
                        },
                        suffixIconPath: AppAssets.iconCalendar,
                        onSuffixPressed: () {
                          showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now()
                                .subtract(const Duration(days: 18250)),
                            lastDate: DateTime.now(),
                          ).then((value) {
                            dateTimeController.text =
                                DateFormat.yMMMd().format(value!);
                          });
                        },
                        hintText: context.l10n.birthDate,
                      ),
                      SizedBox(height: 26),
                      AppTextField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return context.l10n.enterPhone;
                          } else if (value.length != 11) {
                            return context.l10n.phoneMustBe11;
                          } else {
                            return null;
                          }
                        },
                        suffixIconPath: AppAssets.iconPhone,
                        hintText: context.l10n.enterPhoneHint,
                        onSuffixPressed: () {},
                      ),
                      SizedBox(height: 26),
                      AppButton.primary(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              SignUpCubit.get(context).userSignUp(
                                email: emailController.text,
                                phone: phoneController.text,
                                password: passwordController.text,
                                firstName: firstnameController.text,
                                lastName: lastnameController.text,
                              );
                              emailController.clear();
                              passwordController.clear();
                              firstnameController.clear();
                              lastnameController.clear();
                              confirmPasswordController.clear();
                              phoneController.clear();
                              dateTimeController.clear();
                            }
                          },
                          label: context.l10n.signIn),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 19),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            TextButton(
                              onPressed: () {
                                navigateTo(context,
                                    routeName: SignInView.routeName);
                              },
                              child: Text(
                                context.l10n.alreadyHaveAccount,
                                style: GoogleFonts.cairo(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
