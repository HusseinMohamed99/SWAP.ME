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
              text: 'تم إنشاء حسابك بنجاح',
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
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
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
                        'انشاء حساب',
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      SizedBox(height: 15),
                      Text(
                        'أدخل بياناتك للانضمام إلى قايضني',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Gaps.h20,
                      AppTextField(
                        controller: firstnameController,
                        keyboardType: TextInputType.name,
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return 'برجاء إدخال الاسم الأول';
                          }
                          return null;
                        },
                        hintText: 'الاسم الاول',
                        suffixIcon: Icons.supervised_user_circle_sharp,
                        onSuffixPressed: () {},
                      ),
                      SizedBox(height: 26),
                      AppTextField(
                        controller: lastnameController,
                        keyboardType: TextInputType.name,
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return 'برجاء إدخال الاسم الأخير';
                          }
                          return null;
                        },
                        hintText: 'الاسم الاخير',
                        suffixIcon: Icons.person,
                      ),
                      SizedBox(height: 26),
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
                        suffixIcon: Icons.alternate_email_outlined,
                        onSuffixPressed: () {},
                      ),
                      SizedBox(height: 26),
                      AppTextField(
                        controller: passwordController,
                        keyboardType: TextInputType.visiblePassword,
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'برجاء إدخال كلمة المرور';
                          } else if (passwordController.text.trim() !=
                              confirmPasswordController.text.trim()) {
                            return "كلمة المرور ليست متطابقة";
                          }

                          return null;
                        },
                        suffixIcon: SignUpCubit.get(context).suffix,
                        obscureText: SignUpCubit.get(context).isPassword,
                        onSuffixPressed: () {
                          SignUpCubit.get(context).showPassword();
                        },
                        hintText: 'كلمه المرور',
                      ),
                      SizedBox(height: 26),
                      AppTextField(
                        controller: confirmPasswordController,
                        keyboardType: TextInputType.visiblePassword,
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'تأكيد كلمة المرور';
                          } else if (passwordController.text.trim() !=
                              confirmPasswordController.text.trim()) {
                            return "كلمة المرور ليست متطابقة";
                          }

                          return null;
                        },
                        suffixIcon: SignUpCubit.get(context).suffix,
                        obscureText: SignUpCubit.get(context).isPassword,
                        onSuffixPressed: () {
                          SignUpCubit.get(context).showPassword();
                        },
                        hintText: 'تأكيد كلمه المرور',
                      ),
                      SizedBox(height: 26),
                      AppTextField(
                        controller: dateTimeController,
                        keyboardType: TextInputType.datetime,
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return 'برجاء إدخال تاريخ ميلادك';
                          }
                          return null;
                        },
                        suffixIcon: Icons.keyboard_arrow_down,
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
                        hintText: 'تاريخ الميلاد',
                      ),
                      SizedBox(height: 26),
                      AppTextField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return 'برجاء إدخال رقم الهاتف';
                          } else if (value.length != 11) {
                            return 'يجب ان يكون رقم الهاتف مكون من 11 رقم';
                          } else {
                            return null;
                          }
                        },
                        suffixIcon: Icons.phone,
                        hintText: 'ادخل رقم الهاتف',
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
                          label: 'تسجيل الدخول'),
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
                                'هل لديك حساب ؟  تسجيل الدخول الان',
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
