import 'package:flutter/material.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swap_me/features/auth/presentation/views/sign_in_view.dart';
import 'package:swap_me/features/auth/presentation/views/sign_up_view.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/widgets/images/app_logo.dart';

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
            AppLogo(size: 200, radius: 36),
            SizedBox(height: 46),
            Text(
              context.l10n.welcomeTitle,
              style: context.textStyles.headline
                  .copyWith(fontWeight: FontWeight.bold),
            ),
            Gaps.h16,
            Text(
              context.l10n.welcomeBody,
              style: GoogleFonts.cairo(
                color: context.colors.muted,
                fontSize: 15,
                fontWeight: FontWeight.normal,
              ),
            ),
            SizedBox(height: 113),
            AppButton.secondary(
              label: context.l10n.signIn,
              onPressed: () {
                Navigator.pushNamed(context, SignInView.routeName);
              },
            ),
            Gaps.h20,
            AppButton.primary(
              onPressed: () {
                Navigator.pushNamed(context, SignUpView.routeName);
              },
              label: context.l10n.signUp,
            )
          ],
        ),
      ),
    );
  }
}
