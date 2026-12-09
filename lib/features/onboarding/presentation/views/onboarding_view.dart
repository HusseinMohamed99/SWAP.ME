import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:swap_me/core/caching/caching_helper.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/features/onboarding/presentation/views/welcome_view.dart';
import 'package:swap_me/core/widgets/images/app_logo.dart';

/// Onboarding: logo hero, then flat custom-icon feature pages.
class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  static const String routeName = 'onboard';

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final _pageController = PageController();
  bool _isLast = false;

  void _submit() {
    CachingHelper.saveBool('onBoarding', true).then((value) {
      if (value && mounted) {
        Navigator.of(context).pushReplacementNamed(WelcomeView.routeName);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pages = <({String? icon, String title, String body})>[
      (icon: null, title: l10n.onboarding1Title, body: l10n.onboarding1Body),
      (
        icon: AppAssets.iconCategories,
        title: l10n.onboarding2Title,
        body: l10n.onboarding2Body
      ),
      (
        icon: AppAssets.iconSwap,
        title: l10n.onboarding3Title,
        body: l10n.onboarding3Body
      ),
      (
        icon: AppAssets.iconGift,
        title: l10n.onboarding4Title,
        body: l10n.onboarding4Body
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (!_isLast) TextButton(onPressed: _submit, child: Text(l10n.skip)),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: PageView.builder(
              physics: const BouncingScrollPhysics(),
              controller: _pageController,
              onPageChanged: (index) =>
                  setState(() => _isLast = index == pages.length - 1),
              itemCount: pages.length,
              itemBuilder: (context, index) {
                final page = pages[index];
                return Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (page.icon == null)
                        const AppLogo(size: 220, radius: 36)
                      else
                        AppIcon(
                          page.icon!,
                          size: 140,
                          color: context.colors.primary,
                        ),
                      Gaps.h32,
                      Text(
                        page.title,
                        textAlign: TextAlign.center,
                        style: context.textStyles.headline
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                      Gaps.h12,
                      Text(
                        page.body,
                        textAlign: TextAlign.center,
                        style: context.textStyles.body
                            .copyWith(color: context.colors.muted),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Center(
            child: SmoothPageIndicator(
              controller: _pageController,
              count: pages.length,
              effect: ExpandingDotsEffect(
                dotWidth: 10,
                dotHeight: 10,
                dotColor: context.colors.border,
                activeDotColor: context.colors.accent,
                radius: 20,
                spacing: 6,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: _isLast
                ? AppButton.accent(
                    label: l10n.start,
                    iconPath: AppAssets.iconSwap,
                    onPressed: _submit,
                  )
                : AppButton.primary(
                    label: l10n.next,
                    onPressed: () => _pageController.nextPage(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOut,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
