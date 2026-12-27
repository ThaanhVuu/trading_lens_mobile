import 'dart:math' as math;

import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

class InputField extends StatelessWidget {
  final String placeholder;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? errorText;
  final VoidCallback? onFocusLost;
  final TextEditingController? controller;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;

  const InputField({
    super.key,
    required this.placeholder,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
    this.errorText,
    this.onFocusLost,
    this.controller,
    this.onTap,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          foregroundDecoration: BoxDecoration(
            borderRadius: AppRadius.pillAll,
            border: Border.all(
              color: errorText != null
                  ? palette.danger
                  : const Color(0x00000000),
              width: 2,
            ),
          ),
          child: NeuInset(
            // Ô cao theo cỡ chữ của máy để chữ to không bị cắt.
            height: math.max(
              AppSizes.inputHeight,
              MediaQuery.textScalerOf(context).scale(16) * 1.5 +
                  AppSpacing.md * 2,
            ),
            radius: AppRadius.pill,
            child: Focus(
              // Chỉ nghe focus; nếu tự nhận thì phím "Tiếp" dừng ở đây thay vì ô nhập.
              canRequestFocus: false,
              skipTraversal: true,
              onFocusChange: (hasFocus) {
                if (!hasFocus) {
                  onFocusLost?.call();
                }
              },
              child: CupertinoTextField(
                controller: controller,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                onTap: onTap,
                inputFormatters: inputFormatters,
                placeholder: placeholder,
                obscureText: obscureText,
                keyboardType: keyboardType,
                textInputAction: textInputAction,
                cursorColor: palette.accent,
                style: AppTextStyles.body.copyWith(
                  fontSize: 16,
                  color: palette.textPrimary,
                ),
                placeholderStyle: AppTextStyles.body.copyWith(
                  fontSize: 16,
                  color: palette.textSecondary,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.md,
                ),
                decoration: null,
                prefix: Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.lg),
                  child: Icon(icon, size: 20, color: palette.textSecondary),
                ),
                suffix: suffix == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: suffix,
                      ),
              ),
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsetsGeometry.only(
              top: AppSpacing.sm,
              left: AppSpacing.lg,
            ),
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.exclamationmark_circle,
                  size: 14,
                  color: palette.danger,
                ),
                SizedBox(width: AppSpacing.xs),
                Text(
                  errorText!,
                  style: AppTextStyles.label.copyWith(
                    color: context.palette.danger,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
