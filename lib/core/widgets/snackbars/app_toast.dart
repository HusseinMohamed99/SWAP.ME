import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:swap_me/core/theming/color_manager.dart';

/// Toast severity; colors come from the design tokens.
enum AppToastState { success, error, warning }

/// Shows a toast. Has no [BuildContext], so it reads the light token
/// set from [ColorManager] — the single home of raw colors.
void showAppToast({
  required String text,
  required AppToastState state,
}) {
  Fluttertoast.showToast(
    msg: text,
    toastLength: Toast.LENGTH_LONG,
    gravity: ToastGravity.BOTTOM,
    timeInSecForIosWeb: 10,
    backgroundColor: switch (state) {
      AppToastState.success => ColorManager.light.success,
      AppToastState.error => ColorManager.light.error,
      AppToastState.warning => ColorManager.light.warning,
    },
    textColor: ColorManager.light.onPrimary,
    fontSize: 16,
  );
}
