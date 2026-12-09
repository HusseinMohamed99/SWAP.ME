import 'package:flutter/material.dart';

/// Spacing steps (logical pixels, unscaled).
///
/// Layout code uses these steps through [Gaps] instead of raw
/// `SizedBox` values, so rhythm changes happen in one place.
abstract final class AppSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s48 = 48;
}

/// Ready-made spacers: `Gaps.h16` between rows, `Gaps.w8` in a row.
abstract final class Gaps {
  static const Widget h4 = SizedBox(height: AppSpacing.s4);
  static const Widget h8 = SizedBox(height: AppSpacing.s8);
  static const Widget h12 = SizedBox(height: AppSpacing.s12);
  static const Widget h16 = SizedBox(height: AppSpacing.s16);
  static const Widget h20 = SizedBox(height: AppSpacing.s20);
  static const Widget h24 = SizedBox(height: AppSpacing.s24);
  static const Widget h32 = SizedBox(height: AppSpacing.s32);
  static const Widget h48 = SizedBox(height: AppSpacing.s48);

  static const Widget w4 = SizedBox(width: AppSpacing.s4);
  static const Widget w8 = SizedBox(width: AppSpacing.s8);
  static const Widget w12 = SizedBox(width: AppSpacing.s12);
  static const Widget w16 = SizedBox(width: AppSpacing.s16);
  static const Widget w20 = SizedBox(width: AppSpacing.s20);
  static const Widget w24 = SizedBox(width: AppSpacing.s24);
  static const Widget w32 = SizedBox(width: AppSpacing.s32);
}
