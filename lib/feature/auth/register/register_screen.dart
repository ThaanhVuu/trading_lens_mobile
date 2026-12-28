import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/widget/password_field.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/input_field.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_alert_dialog.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/feature/auth/auth_repository.dart';
import 'package:byte_trading_mobile/feature/auth/otp/otp_flows.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _repo = getIt<AuthRepository>();
  String _username = '';
  String _email = '';
  String _password = '';
  String _confirm = '';
  bool _loading = false;

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final missing =
        _username.trim().isEmpty ||
        _email.trim().isEmpty ||
        _password.isEmpty ||
        _confirm.isEmpty;
    if (missing || _password != _confirm) {
      await showCupertinoDialog<void>(
        context: context,
        builder: (ctx) => NeuAlertDialog(
          title: l10n.authRegisterTitle,
          message: missing ? l10n.empty : l10n.passwordMismatch,
          buttonText: l10n.commonOk,
          onPressed: () => Navigator.of(ctx).pop(),
        ),
      );
      return;
    }

    final username = _username.trim();
    final email = _email.trim();
    final password = _password;
    setState(() => _loading = true);
    try {
      await _repo.register(
        username: username,
        email: email,
        password: password,
      );
      if (!mounted) return;
      setState(() => _loading = false);
      await runRegisterOtp(
        context,
        username: username,
        email: email,
        password: password,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      await showCupertinoDialog<void>(
        context: context,
        builder: (ctx) => NeuAlertDialog(
          title: l10n.authRegisterTitle,
          message: l10n.apiErrorText(e.l10nKey),
          buttonText: l10n.commonOk,
          onPressed: () => Navigator.of(ctx).pop(),
        ),
      );
    } finally {
      if (mounted && _loading) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;

    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        backgroundColor: palette.background,
        border: null,
        middle: Text(l10n.authRegisterTitle),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.authRegisterHint,
                style: AppTextStyles.body.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              InputField(
                onChanged: (v) => _username = v,
                placeholder: l10n.authUsernamePlaceholder,
                icon: CupertinoIcons.person,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              InputField(
                onChanged: (v) => _email = v,
                placeholder: l10n.authEmailPlaceholder,
                icon: CupertinoIcons.mail,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              PasswordField(
                onChanged: (v) => _password = v,
                placeholder: l10n.loginPasswordTextFieldPlaceHolder,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              PasswordField(
                onChanged: (v) => _confirm = v,
                placeholder: l10n.authPasswordConfirm,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: AppSpacing.xl),
              NeuPressable(
                fill: palette.accent,
                height: AppSizes.inputHeight,
                radius: AppRadius.pill,
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? CupertinoActivityIndicator(color: palette.onAccent)
                    : Text(
                        l10n.authRegister,
                        style: AppTextStyles.headline.copyWith(
                          color: palette.onAccent,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
