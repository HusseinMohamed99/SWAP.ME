import 'package:flutter/material.dart';
import 'package:swap_me/core/helpers/constants/app_constants.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/remote_config/app_version_gate.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/widgets/images/app_logo.dart';

/// Wraps the app with the Remote Config startup gate.
///
/// - Force update: a full-screen, non-dismissible identity screen
///   replaces the app (back button included) until the user updates.
/// - Maintenance message only: a one-time dismissible dialog over
///   the normal app, in the user's language.
/// - Neither: the app renders untouched.
class StartupGate extends StatefulWidget {
  const StartupGate({
    super.key,
    required this.decision,
    required this.navigatorKey,
    required this.child,
  });

  final GateDecision decision;

  /// The app navigator, used to show the maintenance dialog above
  /// whichever route is current (this widget sits above the
  /// navigator in `MaterialApp.builder`).
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  bool _maintenanceShown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final decision = widget.decision;
    if (_maintenanceShown ||
        decision.requiresUpdate ||
        !decision.hasMaintenanceMessage) {
      return;
    }
    _maintenanceShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigatorContext = widget.navigatorKey.currentContext;
      if (!mounted || navigatorContext == null) return;
      final languageCode =
          Localizations.localeOf(navigatorContext).languageCode;
      showDialog<void>(
        context: navigatorContext,
        builder: (dialogContext) => AlertDialog(
          title: Text(dialogContext.l10n.maintenanceTitle),
          content: Text(decision.maintenanceMessageFor(languageCode)),
          actions: [
            AppButton.primary(
              label: dialogContext.l10n.maintenanceDismiss,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.decision.requiresUpdate) return widget.child;
    return PopScope(
      canPop: false,
      child: ForceUpdateView(decision: widget.decision),
    );
  }
}

/// The blocking update screen, in the navy/blue/violet identity.
class ForceUpdateView extends StatelessWidget {
  const ForceUpdateView({super.key, required this.decision});

  final GateDecision decision;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final languageCode = Localizations.localeOf(context).languageCode;
    final maintenance = decision.maintenanceMessageFor(languageCode);
    return Scaffold(
      backgroundColor: colors.navy,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogo(size: 132, radius: 30),
                const SizedBox(height: 28),
                Text(
                  context.l10n.forceUpdateTitle,
                  textAlign: TextAlign.center,
                  style: context.textStyles.headline.copyWith(
                    color: colors.onPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  context.l10n.forceUpdateBody(decision.latestVersion),
                  textAlign: TextAlign.center,
                  style: context.textStyles.body.copyWith(
                    color: colors.onPrimary.withValues(alpha: 0.88),
                    height: 1.6,
                  ),
                ),
                if (maintenance.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.accent.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: colors.accent.withValues(alpha: 0.65),
                      ),
                    ),
                    child: Text(
                      maintenance,
                      textAlign: TextAlign.center,
                      style: context.textStyles.body.copyWith(
                        color: colors.onPrimary,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Text(
                  context.l10n.forceUpdateCurrentVersion(
                    AppConstants.appVersion,
                  ),
                  textAlign: TextAlign.center,
                  style: context.textStyles.caption.copyWith(
                    color: colors.onPrimary.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
