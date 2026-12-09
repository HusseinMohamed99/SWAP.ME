import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/features/auth/presentation/views/sign_in_view.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/routing/app_router.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/widgets/inputs/app_text_field.dart';
import 'package:swap_me/features/auth/presentation/controller/reset_password_cubit.dart';
import 'package:swap_me/features/auth/presentation/controller/reset_password_state.dart';
import 'package:swap_me/core/routing/app_paths.dart';

class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});
  static const String routeName = AppPaths.forgotPassword;

  @override
  Widget build(BuildContext context) {
    var formKey = GlobalKey<FormState>();
    var emailController = TextEditingController();
    return BlocProvider(
      create: (context) => ResetPasswordCubit(),
      child: BlocConsumer<ResetPasswordCubit, ResetPasswordStates>(
        listener: (context, state) {
          if (state is ResetPasswordSuccessState) {
            navigateAndFinish(context, routeName: SignInView.routeName);
          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                  ),
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'هل نسيت كلمه السر',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    Gaps.h20,
                    Text(
                      'سنرسل اليك  رابط عبر البريد الالكتروني لاعاده\n تعيين كلمه المرور',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(height: 3),
                      textAlign: TextAlign.center,
                    ),
                    Gaps.h24,
                    AppTextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (String? value) {
                        if (value == null || value.isEmpty) {
                          return 'برجاء إدخال البريد الإلكترونى';
                        }
                        return null;
                      },
                      hintText: 'البريد الالكتروني',
                      suffixIcon: Icons.alternate_email,
                    ),
                    const Spacer(),
                    AppButton.primary(
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            ResetPasswordCubit.get(context).resetPassword(
                              email: emailController.text,
                            );
                            emailController.clear();
                          }
                        },
                        label: 'ارسال'),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
