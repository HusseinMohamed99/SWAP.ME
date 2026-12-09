// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'SWAP.ME';

  @override
  String get home => 'الرئيسية';

  @override
  String get categories => 'الأقسام';

  @override
  String get notifications => 'تنبيهاتي';

  @override
  String get myAds => 'إعلاناتي';

  @override
  String get profile => 'حسابي';

  @override
  String get addAd => 'أضف إعلان';

  @override
  String get swap => 'مقايضة';

  @override
  String get noCategoriesYet => 'لا توجد أقسام بعد';

  @override
  String get noAdsYet => 'لا توجد إعلانات بعد';

  @override
  String get somethingWentWrong => 'حدث خطأ ما';
}
