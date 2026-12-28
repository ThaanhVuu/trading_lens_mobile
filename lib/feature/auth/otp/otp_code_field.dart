import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

/// Sáu ô số tách rời. Bên trên là một ô nhập trong suốt duy nhất, nên dán mã,
/// xoá lùi và tự điền OTP của hệ điều hành hoạt động như ô nhập thường.
class OtpCodeField extends StatefulWidget {
  const OtpCodeField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onCompleted,
    required this.semanticLabel,
    this.enabled = true,
    this.hasError = false,
  });

  static const length = 6;

  final TextEditingController controller;
  final FocusNode focusNode;

  /// Người dùng gõ hoặc xoá (không gọi khi xoá bằng `controller.clear()`).
  final VoidCallback onChanged;
  final VoidCallback onCompleted;
  final String semanticLabel;
  final bool enabled;
  final bool hasError;

  @override
  State<OtpCodeField> createState() => _OtpCodeFieldState();
}

class _OtpCodeFieldState extends State<OtpCodeField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_rebuild);
    widget.focusNode.addListener(_rebuild);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    widget.focusNode.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = widget.controller.text;
    final radius = context.isFrost ? 16.0 : AppRadius.md;

    return Stack(
      children: [
        Row(
          children: [
            for (var i = 0; i < OtpCodeField.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(radius),
                    border: Border.all(
                      width: 1.5,
                      color: widget.hasError
                          ? palette.danger
                          : widget.focusNode.hasFocus && i == text.length
                          ? palette.accent
                          : context.isFrost
                          // Ô kính đã có viền riêng.
                          ? const Color(0x00000000)
                          : palette.outline,
                    ),
                  ),
                  child: NeuInset(
                    height: AppSizes.inputHeight,
                    depth: 3,
                    radius: radius,
                    child: Text(
                      i < text.length ? text[i] : '',
                      style: AppTextStyles.title.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        Positioned.fill(
          child: Semantics(
            label: widget.semanticLabel,
            child: CupertinoTextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              autofocus: true,
              readOnly: !widget.enabled,
              showCursor: false,
              decoration: null,
              style: const TextStyle(color: Color(0x00000000)),
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(OtpCodeField.length),
              ],
              onChanged: (value) {
                widget.onChanged();
                if (value.length == OtpCodeField.length) widget.onCompleted();
              },
            ),
          ),
        ),
      ],
    );
  }
}
