import 'package:flutter/material.dart';

/// Directional padding helpers: `start`/`end` keep RTL layouts
/// correct, which matters for this Arabic-first app.
extension WidgetPaddingX on Widget {
  Widget paddingAll(double value) =>
      Padding(padding: EdgeInsetsDirectional.all(value), child: this);

  Widget paddingSymmetric({double horizontal = 0, double vertical = 0}) =>
      Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: horizontal,
          vertical: vertical,
        ),
        child: this,
      );

  Widget paddingOnly({
    double start = 0,
    double end = 0,
    double top = 0,
    double bottom = 0,
  }) =>
      Padding(
        padding: EdgeInsetsDirectional.only(
          start: start,
          end: end,
          top: top,
          bottom: bottom,
        ),
        child: this,
      );

  Widget center() => Center(child: this);

  Widget expanded({int flex = 1}) => Expanded(flex: flex, child: this);
}
