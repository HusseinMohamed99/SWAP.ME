import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swap_me/features/shell/presentation/views/layout_view.dart';
import 'package:swap_me/features/auth/presentation/views/forgot_password_view.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/routing/app_router.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/features/auth/presentation/controller/email_verify_cubit.dart';
import 'package:swap_me/features/auth/presentation/controller/email_verify_state.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/widgets/loaders/app_loading_indicator.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';

class EmailVerifyView extends StatelessWidget {
  const EmailVerifyView({super.key});
  static const String routeName = AppPaths.emailVerify;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (BuildContext context) => EmailVerificationCubit(),
      child: BlocConsumer<EmailVerificationCubit, EmailVerificationStates>(
        listener: (context, state) {
          if (state is SendVerificationSuccessState) {
            showAppToast(
              text: context.l10n.verifyEmailSent,
              state: AppToastState.success,
            );
          } else if (state is SendVerificationErrorState) {
            showAppToast(
              text: state.errorString,
              state: AppToastState.error,
            );
          }
        },
        builder: (context, state) {
          var cubit = EmailVerificationCubit.get(context);
          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              toolbarHeight: 20,
            ),
            body: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    context.l10n.verifyEmailTitle,
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                  Gaps.h20,
                  Text(
                    context.l10n.verifyEmailBody,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(height: 3),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 125),
                  AppIcon(AppAssets.iconMail,
                      size: 96, color: context.colors.secondary),
                  const Spacer(),
                  state is SendVerificationLoadingState
                      ? const Center(
                          child: AppLoadingIndicator(),
                        )
                      : cubit.isEmailSent
                          ? Padding(
                              padding: const EdgeInsets.only(
                                  left: 20, right: 20, top: 19, bottom: 20),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  TextButton(
                                    onPressed: () {
                                      navigateTo(
                                        context,
                                        routeName: ForgotPasswordView.routeName,
                                      );
                                    },
                                    child: Text(
                                      context.l10n.didntReceiveCode,
                                      style: GoogleFonts.cairo(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : AppButton.primary(
                              onPressed: () {
                                cubit.sendEmailVerification();
                              },
                              label: context.l10n.send,
                            ),
                  if (cubit.isEmailSent)
                    AppButton.primary(
                      onPressed: () {
                        cubit.reloadUser().then(
                          (value) {
                            if (cubit.isEmailVerified) {
                              navigateAndFinish(
                                context,
                                routeName: LayoutView.routeName,
                              );
                            } else {}
                          },
                        );
                      },
                      label: context.l10n.homePage,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
