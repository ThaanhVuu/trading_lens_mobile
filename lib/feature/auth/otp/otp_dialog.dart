import 'package:byte_trading_mobile/core/widget/liquid_glass/glass_surface.dart';

import 'dart:async';

import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/feature/auth/auth_models.dart';
import 'package:byte_trading_mobile/feature/auth/auth_repository.dart';
import 'package:byte_trading_mobile/feature/auth/otp/otp_code_field.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

/// Trả về phiên đăng nhập khi OTP đúng, `null` khi người dùng đóng hộp thoại.
Future<AuthenticatedSession?> showOtpDialog(
  BuildContext context, {
  required String title,
  required String message,
  required Future<AuthenticatedSession> Function(String otp) onVerify,
  required Future<void> Function() onResend,
  Duration cooldown = otpResendCooldown,
}) => showCupertinoDialog<AuthenticatedSession>(
  context: context,
  builder: (_) => OtpDialog(
    title: title,
    message: message,
    onVerify: onVerify,
    onResend: onResend,
    cooldown: cooldown,
  ),
);

class OtpDialog extends StatefulWidget {
  const OtpDialog({
    super.key,
    required this.title,
    required this.message,
    required this.onVerify,
    required this.onResend,
    this.cooldown = otpResendCooldown,
  });

  /// Thời gian chờ còn lại lúc mở hộp thoại.
  final Duration cooldown;

  final String title;
  final String message;
  final Future<AuthenticatedSession> Function(String otp) onVerify;

  /// Yêu cầu backend gửi mã mới.
  final Future<void> Function() onResend;

  @override
  State<OtpDialog> createState() => _OtpDialogState();
}

class _OtpDialogState extends State<OtpDialog> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _secondsLeft = 0;
  bool _verifying = false;
  bool _resending = false;
  bool _resent = false;
  String? _errorKey;

  bool get _busy => _verifying || _resending;

  @override
  void initState() {
    super.initState();
    _startCooldown(widget.cooldown);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startCooldown([Duration cooldown = otpResendCooldown]) {
    _timer?.cancel();
    final total = (cooldown.inMilliseconds / 1000).ceil();
    _secondsLeft = total;
    if (total <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      // `tick` tính cả những nhịp bị lỡ khi app chạy nền.
      final left = total - timer.tick;
      if (left <= 0) timer.cancel();
      setState(() => _secondsLeft = left > 0 ? left : 0);
    });
  }

  Future<void> _verify() async {
    if (_busy) return;
    final otp = _code.text;
    if (otp.length != OtpCodeField.length) {
      setState(() => _errorKey = const ApiException('auth.otp_format').l10nKey);
      return;
    }

    setState(() {
      _verifying = true;
      _errorKey = null;
      _resent = false;
    });
    try {
      final session = await widget.onVerify(otp);
      if (mounted) Navigator.of(context).pop(session);
    } on ApiException catch (e) {
      if (!mounted) return;
      // Lỗi mạng thì giữ mã để bấm xác nhận lại; mã sai thì xoá để nhập lại.
      if (e.code != ApiException.network) _code.clear();
      setState(() {
        _verifying = false;
        _errorKey = e.l10nKey;
      });
      _focus.requestFocus();
    }
  }

  Future<void> _resend() async {
    if (_busy || _secondsLeft > 0) return;
    setState(() {
      _resending = true;
      _errorKey = null;
      _resent = false;
    });
    try {
      await widget.onResend();
      if (!mounted) return;
      _code.clear();
      setState(() {
        _resending = false;
        _resent = true;
        _startCooldown();
      });
      _focus.requestFocus();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _resending = false;
        _errorKey = e.l10nKey;
        // Backend còn đang cooldown thì đếm lại, tránh bấm dồn.
        if (e.code == 'common.too_many_requests') _startCooldown();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final canResend = !_busy && _secondsLeft == 0;

    return PopScope(
      canPop: !_busy,
      // Đẩy hộp thoại lên khi bàn phím mở.
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 150),
        padding:
            MediaQuery.viewInsetsOf(context) +
            const EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: SingleChildScrollView(
            child: GlassBlur(
              borderRadius: BorderRadius.circular(28),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 340),
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: context.isGlass
                      ? palette.surfaceElevated
                      : palette.surface,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: palette.shadowDark.withValues(alpha: 0.6),
                      offset: const Offset(0, 12),
                      blurRadius: 32,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headline.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      widget.message,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    OtpCodeField(
                      controller: _code,
                      focusNode: _focus,
                      enabled: !_verifying,
                      hasError: _errorKey != null,
                      semanticLabel: l10n.authOtpPlaceholder,
                      onChanged: () {
                        if (_errorKey != null) setState(() => _errorKey = null);
                      },
                      onCompleted: () {
                        HapticFeedback.selectionClick();
                        _verify();
                      },
                    ),
                    if (_errorKey != null || _resent) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        _errorKey != null
                            ? l10n.apiError(_errorKey!)
                            : l10n.authOtpResent,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.label.copyWith(
                          color: _errorKey != null
                              ? palette.danger
                              : palette.accent,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    NeuPressable(
                      width: double.infinity,
                      height: AppSizes.buttonHeight,
                      radius: AppRadius.pill,
                      onPressed: _busy ? null : _verify,
                      child: _verifying
                          ? CupertinoActivityIndicator(color: palette.accent)
                          : Text(
                              l10n.authConfirmOtp,
                              style: AppTextStyles.headline.copyWith(
                                fontWeight: FontWeight.w900,
                                color: palette.accent,
                              ),
                            ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    CupertinoButton(
                      onPressed: canResend ? _resend : null,
                      child: _resending
                          ? CupertinoActivityIndicator(color: palette.accent)
                          : Text(
                              _secondsLeft > 0
                                  ? l10n.authResendOtpIn(_secondsLeft)
                                  : l10n.authResendOtp,
                              style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.w700,
                                color: canResend
                                    ? palette.accent
                                    : palette.textSecondary,
                              ),
                            ),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: _busy
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: Text(
                        l10n.commonClose,
                        style: AppTextStyles.body.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
