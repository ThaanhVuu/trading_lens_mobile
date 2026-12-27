import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/input_field.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_alert_dialog.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/feature/auth/auth_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Quên mật khẩu ([change] = false) hoặc đổi mật khẩu khi đã đăng nhập.
/// Bước một gửi OTP vào email, bước hai nhập mã và mật khẩu mới.
class PasswordScreen extends StatefulWidget {
  const PasswordScreen({
    super.key,
    required this.repository,
    this.change = false,
  });

  final AuthRepository repository;
  final bool change;

  @override
  State<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends State<PasswordScreen> {
  String _username = '';
  String _current = '';
  String _otp = '';
  String _password = '';
  String _confirm = '';
  bool _sent = false;
  bool _loading = false;

  Future<void> _alert(
    String title,
    String message, {
    IconData icon = CupertinoIcons.exclamationmark_circle,
  }) => showCupertinoDialog<void>(
    context: context,
    builder: (ctx) => NeuAlertDialog(
      icon: icon,
      title: title,
      message: message,
      buttonText: AppLocalizations.of(context).commonOk,
      onPressed: () => Navigator.of(ctx).pop(),
    ),
  );

  Future<void> _run(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    final title = widget.change ? l10n.passwordChange : l10n.authForgetPassword;
    setState(() => _loading = true);
    try {
      await action();
    } on ApiException catch (e) {
      if (mounted) await _alert(title, l10n.apiError(e.l10nKey));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendCode() async {
    final l10n = AppLocalizations.of(context);
    if (!widget.change && _username.trim().isEmpty) {
      return _alert(l10n.authForgetPassword, l10n.passwordFillAll);
    }
    await _run(() async {
      widget.change
          ? await widget.repository.requestPasswordChange()
          : await widget.repository.forgotPassword(_username.trim());
      if (mounted) setState(() => _sent = true);
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final title = widget.change ? l10n.passwordChange : l10n.authForgetPassword;
    if (_otp.trim().isEmpty ||
        _password.isEmpty ||
        (widget.change && _current.isEmpty)) {
      return _alert(title, l10n.passwordFillAll);
    }
    if (_password != _confirm) return _alert(title, l10n.passwordMismatch);

    await _run(() async {
      widget.change
          ? await widget.repository.changePassword(
              currentPassword: _current,
              otp: _otp.trim(),
              newPassword: _password,
            )
          : await widget.repository.resetPassword(
              username: _username.trim(),
              otp: _otp.trim(),
              newPassword: _password,
            );
      if (!mounted) return;
      await _alert(
        title,
        l10n.passwordDone,
        icon: CupertinoIcons.checkmark_circle,
      );
      if (!mounted) return;
      // Máy chủ đã thu hồi mọi phiên, nên đăng xuất luôn ở máy này.
      if (widget.change) await context.read<AuthSessionCubit>().forceLogout();
      if (mounted) context.go(AppRouter.login);
    });
  }

  Widget _field(
    String placeholder,
    IconData icon,
    ValueChanged<String> onChanged, {
    bool secret = false,
    TextInputType? keyboard,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: InputField(
      placeholder: placeholder,
      icon: icon,
      onChanged: onChanged,
      obscureText: secret,
      keyboardType: keyboard,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;

    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: palette.background,
        border: null,
        middle: Text(
          widget.change ? l10n.passwordChange : l10n.authForgetPassword,
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          children: [
            Text(
              !_sent
                  ? l10n.passwordHint
                  : widget.change
                  ? l10n.passwordSentOwnHint
                  : l10n.passwordSentHint,
              style: AppTextStyles.body.copyWith(color: palette.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (!widget.change)
              _field(
                l10n.authUsernamePlaceholder,
                CupertinoIcons.person,
                (v) => _username = v,
              ),
            if (_sent) ...[
              if (widget.change)
                _field(
                  l10n.passwordCurrent,
                  CupertinoIcons.lock,
                  (v) => _current = v,
                  secret: true,
                ),
              _field(
                l10n.authOtpPlaceholder,
                CupertinoIcons.number,
                (v) => _otp = v,
                keyboard: TextInputType.number,
              ),
              _field(
                l10n.passwordNew,
                CupertinoIcons.lock,
                (v) => _password = v,
                secret: true,
              ),
              _field(
                l10n.passwordConfirm,
                CupertinoIcons.lock,
                (v) => _confirm = v,
                secret: true,
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            NeuPressable(
              height: AppSizes.inputHeight,
              radius: AppRadius.pill,
              onPressed: _loading ? null : (_sent ? _submit : _sendCode),
              child: _loading
                  ? CupertinoActivityIndicator(color: palette.accent)
                  : Text(
                      _sent ? l10n.passwordSubmit : l10n.passwordSendCode,
                      style: AppTextStyles.headline.copyWith(
                        color: palette.accent,
                      ),
                    ),
            ),
            if (_sent)
              CupertinoButton(
                onPressed: _loading ? null : _sendCode,
                child: Text(l10n.passwordResend),
              ),
          ],
        ),
      ),
    );
  }
}
