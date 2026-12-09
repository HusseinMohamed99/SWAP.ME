// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SWAP.ME';

  @override
  String get home => 'Home';

  @override
  String get categories => 'Categories';

  @override
  String get notifications => 'My notifications';

  @override
  String get myAds => 'My ads';

  @override
  String get profile => 'My account';

  @override
  String get addAd => 'Add an ad';

  @override
  String get swap => 'Swap';

  @override
  String get noCategoriesYet => 'No categories yet';

  @override
  String get noAdsYet => 'No ads yet';

  @override
  String get somethingWentWrong => 'Something went wrong';
}
