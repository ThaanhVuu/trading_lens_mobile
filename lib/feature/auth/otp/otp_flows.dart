import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/feature/auth/auth_models.dart';
import 'package:byte_trading_mobile/feature/auth/auth_repository.dart';
import 'package:byte_trading_mobile/feature/auth/otp/otp_dialog.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// OTP xác nhận đăng ký. Gửi lại mã = gọi lại đăng ký với cùng thông tin.
Future<void> runRegisterOtp(
  BuildContext context, {
  required String username,
  required String email,
  required String password,
}) async {
  final repo = getIt<AuthRepository>();
  final l10n = AppLocalizations.of(context);
  final session = await showOtpDialog(
    context,
    title: l10n.authOtpTitle,
    message: '${l10n.authOtpPlaceholder} ($email)',
    onVerify: (otp) => repo.confirmRegister(email: email, otp: otp),
    onResend: () =>
        repo.register(username: username, email: email, password: password),
    cooldown: repo.registerCooldownLeft(email),
  );
  if (session != null && context.mounted) await _finish(context, session);
}

/// OTP thiết bị mới. [requestNewToken] đăng nhập lại để backend gửi mã mới.
/// Trả về `false` khi người dùng đóng hộp thoại.
Future<bool> runDeviceOtp(
  BuildContext context, {
  required String verifyDeviceToken,
  required Future<String> Function() requestNewToken,
}) async {
  final repo = getIt<AuthRepository>();
  final l10n = AppLocalizations.of(context);
  var token = verifyDeviceToken;
  final session = await showOtpDialog(
    context,
    title: l10n.authDeviceOtpTitle,
    message: l10n.authDeviceOtpHint,
    onVerify: (otp) => repo.verifyDeviceOtp(verifyDeviceToken: token, otp: otp),
    onResend: () async => token = await requestNewToken(),
    cooldown: repo.deviceCooldownLeft(verifyDeviceToken),
  );
  if (session == null) return false;
  if (context.mounted) await _finish(context, session);
  return true;
}

Future<void> _finish(BuildContext context, AuthenticatedSession session) async {
  await context.read<AuthSessionCubit>().onAuthenticated(
    accessToken: session.accessToken,
    refreshToken: session.refreshToken,
  );
  if (context.mounted) context.go(AppRouter.home);
}
