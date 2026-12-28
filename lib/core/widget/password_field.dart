import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/input_field.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_box.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Ô mật khẩu có nút hiện hoặc ẩn chữ.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.placeholder,
    required this.onChanged,
    this.textInputAction,
  });

  final String placeholder;
  final ValueChanged<String> onChanged;
  final TextInputAction? textInputAction;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => InputField(
    placeholder: widget.placeholder,
    icon: CupertinoIcons.lock,
    onChanged: widget.onChanged,
    obscureText: _hidden,
    keyboardType: TextInputType.visiblePassword,
    textInputAction: widget.textInputAction,
    suffix: PasswordEye(
      hidden: _hidden,
      onPressed: () => setState(() => _hidden = !_hidden),
    ),
  );
}

class PasswordEye extends StatelessWidget {
  const PasswordEye({super.key, required this.hidden, required this.onPressed});

  final bool hidden;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => CupertinoButton(
    padding: EdgeInsets.zero,
    onPressed: onPressed,
    child: NeuBox(
      width: 36,
      height: 36,
      radius: AppRadius.pill,
      depth: 3,
      child: Icon(
        hidden ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
        size: 18,
        color: context.palette.textSecondary,
        semanticLabel: hidden
            ? context.l10n.passwordShow
            : context.l10n.passwordHide,
      ),
    ),
  );
}
