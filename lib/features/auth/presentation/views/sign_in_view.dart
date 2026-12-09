import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swap_me/features/shell/presentation/views/layout_view.dart';
import 'package:swap_me/features/auth/presentation/views/forgot_password_view.dart';
import 'package:swap_me/features/auth/presentation/views/sign_up_view.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/routing/app_router.dart';
import 'package:swap_me/core/widgets/inputs/app_text_field.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/core/helpers/constants/app_constants.dart';
import 'package:swap_me/features/auth/presentation/controller/sign_in_cubit.dart';
import 'package:swap_me/features/auth/presentation/controller/sign_in_state.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/core/caching/caching_helper.dart';
import 'package:swap_me/core/auth/app_session.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';

class SignInView extends StatelessWidget {
  const SignInView({super.key});
  static const String routeName = 'signIn';

  @override
  Widget build(BuildContext context) {
    var formKey = GlobalKey<FormState>();
    var emailController = TextEditingController();
    var passwordController = TextEditingController();
    return BlocProvider(
      create: (BuildContext context) => SignInCubit(),
      child: BlocConsumer<SignInCubit, SignInStates>(
        listener: (context, state) {
          if (state is SignInLoadingState) {}
          if (state is SignInSuccessState) {
            showAppToast(
              text: context.l10n.signInSuccess,
              state: AppToastState.success,
            );
            CachingHelper.saveString(AppConstants.userIdCacheKey, state.uid)
                .then((value) {
              AppSession.userId = state.uid;

              SwapCubit.get(context).getUserData();
              SwapCubit.get(context).getMyAdsData(AppSession.userId);
              navigateAndFinish(context, routeName: LayoutView.routeName);
            });
          } else if (state is SignInErrorState) {
            showAppToast(
              text: state.error,
              state: AppToastState.error,
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(automaticallyImplyLeading: false, actions: [
              IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: AppIcon(
                    AppAssets.iconBack,
                  )),
            ]),
            body: Padding(
              padding: const EdgeInsets.all(20.0),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 100),
                      Text(
                        context.l10n.signIn,
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      SizedBox(height: 36),
                      Text(
                        context.l10n.signInBody,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: 67),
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
                      ),
                      SizedBox(height: 26),
                      AppTextField(
                        controller: passwordController,
                        keyboardType: TextInputType.visiblePassword,
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return context.l10n.enterPassword;
                          }
                          return null;
                        },
                        suffixIconPath: SignInCubit.get(context).isPassword
                            ? AppAssets.iconEye
                            : AppAssets.iconEyeOff,
                        obscureText: SignInCubit.get(context).isPassword,
                        onSuffixPressed: () {
                          SignInCubit.get(context).showPassword();
                        },
                        hintText: context.l10n.password,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                            left: 20, right: 20, top: 19, bottom: 73),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            TextButton(
                              onPressed: () {
                                navigateTo(context,
                                    routeName: ForgotPasswordView.routeName);
                              },
                              child: Text(
                                context.l10n.forgotPasswordQ,
                                style: GoogleFonts.cairo(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppButton.primary(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              SignInCubit.get(context).userSignIn(
                                email: emailController.text,
                                password: passwordController.text,
                              );
                              emailController.clear();
                              passwordController.clear();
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
                                    routeName: SignUpView.routeName);
                              },
                              child: Text(
                                context.l10n.noAccount,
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
