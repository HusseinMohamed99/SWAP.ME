import 'package:flutter/material.dart';

/// Small, single-topic [BuildContext] getters.
///
/// Uses the `sizeOf`/`paddingOf` variants so widgets rebuild only
/// when the value they actually read changes.
extension ContextX on BuildContext {
  double get width => MediaQuery.sizeOf(this).width;
  double get height => MediaQuery.sizeOf(this).height;
  double get keyboardHeight => MediaQuery.viewInsetsOf(this).bottom;
  double get topSafeArea => MediaQuery.paddingOf(this).top;
  double get bottomSafeArea => MediaQuery.paddingOf(this).bottom;

  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
