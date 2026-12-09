import 'package:flutter/material.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';

/// The app's text field, in the HayahBook core style: the API mirrors
/// Flutter's own parameter names as optionals, and every style value
/// (fill, borders, radius, hint) comes from the theme tokens — no
/// literal colors at call sites.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.hintText,
    this.labelText,
    this.obscureText = false,
    this.suffixIconPath,
    this.onSuffixPressed,
    this.onTap,
    this.onChanged,
    this.onFieldSubmitted,
    this.maxLines = 1,
    this.maxLength,
    this.readOnly = false,
    this.focusNode,
  });

  final TextEditingController controller;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final String? hintText;
  final String? labelText;
  final bool obscureText;
  final String? suffixIconPath;
  final VoidCallback? onSuffixPressed;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final int maxLines;
  final int? maxLength;
  final bool readOnly;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(color: color),
        );
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      obscureText: obscureText,
      onTap: onTap,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      maxLines: maxLines,
      maxLength: maxLength,
      readOnly: readOnly,
      focusNode: focusNode,
      textAlignVertical: TextAlignVertical.center,
      style: context.textStyles.title.copyWith(color: colors.onSurface),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.fromLTRB(20, 8, 8, 20),
        fillColor: colors.surface,
        filled: true,
        hintText: hintText,
        hintStyle: context.textStyles.body.copyWith(color: colors.muted),
        labelText: labelText,
        labelStyle: context.textStyles.body.copyWith(color: colors.primary),
        suffixIcon: suffixIconPath == null
            ? null
            : IconButton(
                padding: EdgeInsets.zero,
                onPressed: onSuffixPressed,
                icon: AppIcon(suffixIconPath!, color: colors.muted, size: 24),
              ),
        focusedBorder: border(colors.primary),
        enabledBorder: border(colors.border),
        errorBorder: border(colors.error),
        focusedErrorBorder: border(colors.error),
        errorStyle: context.textStyles.body.copyWith(color: colors.error),
      ),
    );
  }
}
