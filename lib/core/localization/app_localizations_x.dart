import 'package:flutter/widgets.dart';
import 'package:swap_me/core/localization/app_localizations.dart';

/// `context.l10n.home` — short access to localized strings.
extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
