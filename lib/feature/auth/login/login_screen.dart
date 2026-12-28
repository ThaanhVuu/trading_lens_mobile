import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/state/field_error.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/input_field.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_alert_dialog.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_box.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/feature/auth/auth_models.dart';
import 'package:byte_trading_mobile/feature/auth/auth_repository.dart';
import 'package:byte_trading_mobile/feature/auth/login/login_cubit.dart';
import 'package:byte_trading_mobile/feature/auth/otp/otp_flows.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  String? _fieldErrorText(AppLocalizations l10n, FieldError? error) =>
      switch (error) {
        null => null,
        FieldError.empty => l10n.empty,
        FieldError.invalidEmail => l10n.errorEmailInvalid,
      };

  void _showFormError(
    BuildContext context,
    AppLocalizations l10n,
    String errorKey,
  ) {
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => NeuAlertDialog(
        title: l10n.loginErrorTitle,
        message: l10n.apiErrorText(errorKey),
        buttonText: l10n.commonOk,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
    );
  }

  /// Đăng nhập lại bằng đúng thông tin vừa dùng, để gửi lại OTP.
  Future<LoginOutcome> Function() _relogin(LoginState state) {
    final identifier = state.identifier.trim();
    final password = state.password;
    return () => getIt<AuthRepository>().login(
      identifier: identifier,
      password: password,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final cubit = context.read<LoginCubit>();

    final obscurePassword = context.select(
      (LoginCubit c) => c.state.obscurePassword,
    );
    final emailError = context.select((LoginCubit c) => c.state.emailError);
    final passwordError = context.select(
      (LoginCubit c) => c.state.passwordError,
    );
    final isLoading = context.select(
      (LoginCubit c) => c.state.status.isLoading,
    );

    return BlocListener<LoginCubit, LoginState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == RequestStatus.success) {
          switch (state.outcome) {
            case LoginAuthenticated():
              context.go(AppRouter.home);
            case LoginDeviceOtpRequired(:final verifyDeviceToken):
              final relogin = _relogin(state);
              runDeviceOtp(
                context,
                verifyDeviceToken: verifyDeviceToken,
                requestNewToken: () async => switch (await relogin()) {
                  LoginDeviceOtpRequired(:final verifyDeviceToken) =>
                    verifyDeviceToken,
                  _ => throw const ApiException(ApiException.unknown),
                },
              );
            case LoginAccountSelectionRequired() && final req:
              context.push(
                AppRouter.selectAccount,
                extra: (challenge: req, relogin: _relogin(state)),
              );
            case null:
              context.go(AppRouter.home);
          }
          return;
        }
        final formError = state.formError;
        if (formError != null) {
          _showFormError(context, l10n, formError);
        }
      },
      child: AppScaffold(
        backgroundColor: palette.background,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(
                left: AppSpacing.screenH,
                right: AppSpacing.screenH,
                bottom: AppSpacing.xxl * 2,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _LoginLogo(visible: !keyboardOpen),
                    Text(
                      l10n.loginTitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.title.copyWith(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.loginHint,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    InputField(
                      errorText: _fieldErrorText(l10n, emailError),
                      onFocusLost: cubit.emailFocusLost,
                      onChanged: cubit.emailChanged,
                      placeholder: l10n.loginUsernameTextFieldPlaceHolder,
                      icon: CupertinoIcons.person,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    InputField(
                      errorText: _fieldErrorText(l10n, passwordError),
                      onFocusLost: cubit.passwordFocusLost,
                      onChanged: cubit.passwordChanged,
                      placeholder: l10n.loginPasswordTextFieldPlaceHolder,
                      icon: CupertinoIcons.lock,
                      obscureText: obscurePassword,
                      keyboardType: TextInputType.visiblePassword,
                      textInputAction: TextInputAction.done,
                      onSubmitted: isLoading ? null : (_) => cubit.submit(),
                      suffix: CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: cubit.togglePasswordVisibility,
                        child: NeuBox(
                          width: 36,
                          height: 36,
                          radius: AppRadius.pill,
                          depth: 3,
                          child: Icon(
                            obscurePassword
                                ? CupertinoIcons.eye
                                : CupertinoIcons.eye_slash,
                            size: 18,
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: CupertinoButton(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                        ),
                        onPressed: () => context.push(AppRouter.forgotPassword),
                        child: Text(
                          l10n.authForgetPassword,
                          style: AppTextStyles.body.copyWith(
                            color: palette.accent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    NeuPressable(
                      padding: EdgeInsets.zero,
                      height: AppSizes.inputHeight,
                      radius: AppRadius.pill,
                      onPressed: isLoading ? null : cubit.submit,
                      child: isLoading
                          ? CupertinoActivityIndicator(color: palette.accent)
                          : Text(
                              l10n.loginTextButton,
                              style: AppTextStyles.headline.copyWith(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: palette.accent,
                              ),
                            ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CupertinoButton(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                          ),
                          onPressed: () => context.go(AppRouter.home),
                          child: Text(
                            l10n.loginSkip,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w600,
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                        Text(
                          l10n.or,
                          style: AppTextStyles.body.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                        CupertinoButton(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                          ),
                          onPressed: () => context.push(AppRouter.register),
                          child: Text(
                            l10n.authRegister,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w700,
                              color: palette.accent,
                            ),
                          ),
                        ),
                      ],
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

class _LoginLogo extends StatelessWidget {
  const _LoginLogo({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ClipRect(
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        heightFactor: visible ? 1 : 0,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          opacity: visible ? 1 : 0,
          child: Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.lg,
              bottom: AppSpacing.xl,
            ),
            child: Center(
              child: RepaintBoundary(
                child: NeuBox(
                  width: 96,
                  height: 96,
                  radius: AppRadius.pill,
                  depth: 5,
                  child: NeuInset(
                    height: 68,
                    width: 68,
                    radius: AppRadius.pill,
                    child: Icon(
                      CupertinoIcons.graph_circle,
                      size: 36,
                      color: palette.accent,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
