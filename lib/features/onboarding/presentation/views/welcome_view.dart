import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swap_me/features/auth/presentation/views/sign_in_view.dart';
import 'package:swap_me/features/auth/presentation/views/sign_up_view.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/routing/app_paths.dart';

class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key});
  static const String routeName = AppPaths.welcome;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        toolbarHeight: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/images/Group 33.svg',
              width: double.infinity,
              height: 100,
            ),
            SizedBox(height: 46),
            Text(
              'مرحبا بكم في قايضني',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            Gaps.h16,
            Text(
              'هو تطبيق يمكن من الأشخاص تبادل/ مبادله اغراضهم',
              style: GoogleFonts.cairo(
                color: const Color.fromARGB(255, 152, 150, 150),
                fontSize: 15,
                fontWeight: FontWeight.normal,
              ),
            ),
            SizedBox(height: 113),
            AppButton.secondary(
              label: 'تسجيل الدخول',
              onPressed: () {
                Navigator.pushNamed(context, SignInView.routeName);
              },
            ),
            Gaps.h20,
            AppButton.primary(
              onPressed: () {
                Navigator.pushNamed(context, SignUpView.routeName);
              },
              label: 'انشاء حساب',
            )
          ],
        ),
      ),
    );
  }
}
