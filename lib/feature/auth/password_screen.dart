import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/widget/password_field.dart';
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
import 'package:byte_trading_mobile/feature/auth/otp/otp_dialog.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Quên mật khẩu ([change] = false) hoặc đổi mật khẩu khi đã đăng nhập.
/// Quên: gửi OTP trước, rồi nhập mã và mật khẩu mới. Đổi: nhập đủ mật khẩu trước,
/// máy chủ kiểm tra đạt mới gửi OTP để xác nhận.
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

  /// Trả về sai khi thất bại, lúc đó đã báo lỗi.
  Future<bool> _run(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    final title = widget.change ? l10n.passwordChange : l10n.authForgetPassword;
    setState(() => _loading = true);
    String? error;
    try {
      await action();
    } on ApiException catch (e) {
      error = l10n.apiErrorText(e.l10nKey);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
    if (error != null && mounted) await _alert(title, error);
    return error == null;
  }

  Future<void> _sendCode() async {
    final l10n = AppLocalizations.of(context);
    if (_username.trim().isEmpty) {
      return _alert(l10n.authForgetPassword, l10n.passwordFillAll);
    }
    await _run(() async {
      await widget.repository.forgotPassword(_username.trim());
      if (mounted) setState(() => _sent = true);
    });
  }

  Future<void> _reset() async {
    final l10n = AppLocalizations.of(context);
    if (_otp.trim().isEmpty || _password.isEmpty) {
      return _alert(l10n.authForgetPassword, l10n.passwordFillAll);
    }
    if (_password != _confirm) {
      return _alert(l10n.authForgetPassword, l10n.passwordMismatch);
    }
    final done = await _run(
      () => widget.repository.resetPassword(
        username: _username.trim(),
        otp: _otp.trim(),
        newPassword: _password,
      ),
    );
    if (done) await _done(l10n.authForgetPassword);
  }

  Future<void> _change() async {
    final l10n = AppLocalizations.of(context);
    if (_current.isEmpty || _password.isEmpty || _confirm.isEmpty) {
      return _alert(l10n.passwordChange, l10n.passwordFillAll);
    }
    if (_password != _confirm) {
      return _alert(l10n.passwordChange, l10n.passwordMismatch);
    }
    final repository = widget.repository;
    final current = _current;
    final password = _password;
    Future<void> requestCode() => repository.requestPasswordChange(
      currentPassword: current,
      newPassword: password,
    );
    if (!await _run(requestCode) || !mounted) return;
    final session = context.read<AuthSessionCubit>();
    final changed = await showOtpDialog<bool>(
      context,
      title: l10n.authOtpTitle,
      message: l10n.passwordSentOwnHint,
      onVerify: (otp) async {
        // Máy chủ thu hồi mọi phiên, nên đăng xuất luôn ở máy này.
        await session.endSession(
          () => repository.changePassword(
            currentPassword: current,
            otp: otp,
            newPassword: password,
          ),
        );
        return true;
      },
      onResend: requestCode,
      cooldown: repository.passwordCooldownLeft,
    );
    if (changed == true) await _done(l10n.passwordChange);
  }

  Future<void> _done(String title) async {
    if (!mounted) return;
    await _alert(
      title,
      AppLocalizations.of(context).passwordDone,
      icon: CupertinoIcons.checkmark_circle,
    );
    if (mounted) context.go(AppRouter.login);
  }

  Widget _field(
    String placeholder,
    IconData icon,
    ValueChanged<String> onChanged, {
    bool secret = false,
    TextInputType? keyboard,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: secret
        ? PasswordField(placeholder: placeholder, onChanged: onChanged)
        : InputField(
            placeholder: placeholder,
            icon: icon,
            onChanged: onChanged,
            keyboardType: keyboard,
          ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;

    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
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
              widget.change
                  ? l10n.passwordChangeHint
                  : _sent
                  ? l10n.passwordSentHint
                  : l10n.passwordHint,
              style: AppTextStyles.body.copyWith(color: palette.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (!widget.change)
              _field(
                l10n.authUsernamePlaceholder,
                CupertinoIcons.person,
                (v) => _username = v,
              ),
            if (widget.change)
              _field(
                l10n.passwordCurrent,
                CupertinoIcons.lock,
                (v) => _current = v,
                secret: true,
              )
            else if (_sent)
              _field(
                l10n.authOtpPlaceholder,
                CupertinoIcons.number,
                (v) => _otp = v,
                keyboard: TextInputType.number,
              ),
            if (widget.change || _sent) ...[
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
              fill: palette.accent,
              height: AppSizes.inputHeight,
              radius: AppRadius.pill,
              onPressed: _loading
                  ? null
                  : widget.change
                  ? _change
                  : _sent
                  ? _reset
                  : _sendCode,
              child: _loading
                  ? CupertinoActivityIndicator(color: palette.onAccent)
                  : Text(
                      widget.change
                          ? l10n.passwordContinue
                          : _sent
                          ? l10n.passwordSubmit
                          : l10n.passwordSendCode,
                      style: AppTextStyles.headline.copyWith(
                        color: palette.onAccent,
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
