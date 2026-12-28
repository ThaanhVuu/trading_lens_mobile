import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_alert_dialog.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/feature/auth/auth_models.dart';
import 'package:byte_trading_mobile/feature/auth/auth_repository.dart';
import 'package:byte_trading_mobile/feature/auth/otp/otp_flows.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SelectAccountScreen extends StatefulWidget {
  const SelectAccountScreen({
    super.key,
    required this.challenge,
    required this.relogin,
  });

  final LoginAccountSelectionRequired challenge;

  /// Đăng nhập lại để lấy challenge mới khi gửi lại OTP.
  final Future<LoginOutcome> Function() relogin;

  @override
  State<SelectAccountScreen> createState() => _SelectAccountScreenState();
}

class _SelectAccountScreenState extends State<SelectAccountScreen> {
  final _repo = getIt<AuthRepository>();
  bool _loading = false;

  /// Challenge chỉ dùng được một lần, nên gửi lại OTP phải đăng nhập rồi chọn lại.
  Future<String> _requestNewToken(AccountOption option) async {
    final challenge = await widget.relogin();
    if (challenge is LoginAccountSelectionRequired) {
      final outcome = await _repo.selectAccount(
        challengeToken: challenge.challengeToken,
        selectedUserId: option.userId,
      );
      if (outcome is LoginDeviceOtpRequired) return outcome.verifyDeviceToken;
    }
    throw const ApiException(ApiException.unknown);
  }

  Future<void> _pick(AccountOption option) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _loading = true);
    try {
      final outcome = await _repo.selectAccount(
        challengeToken: widget.challenge.challengeToken,
        selectedUserId: option.userId,
      );
      if (!mounted) return;
      switch (outcome) {
        case LoginAuthenticated(:final session):
          await context.read<AuthSessionCubit>().onAuthenticated(
            accessToken: session.accessToken,
            refreshToken: session.refreshToken,
          );
          if (!mounted) return;
          context.go(AppRouter.home);
        case LoginDeviceOtpRequired(:final verifyDeviceToken):
          setState(() => _loading = false);
          final verified = await runDeviceOtp(
            context,
            verifyDeviceToken: verifyDeviceToken,
            requestNewToken: () => _requestNewToken(option),
          );
          // Challenge đã tiêu: đóng hộp thoại thì quay về đăng nhập.
          if (!verified && mounted && context.canPop()) context.pop();
        case LoginAccountSelectionRequired():
          break;
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      await showCupertinoDialog<void>(
        context: context,
        builder: (ctx) => NeuAlertDialog(
          title: l10n.authSelectAccountTitle,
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
        middle: Text(l10n.authSelectAccountTitle),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.authSelectAccountHint,
                style: AppTextStyles.body.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (_loading)
                Center(child: CupertinoActivityIndicator(color: palette.accent))
              else
                NeuSectionCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (
                        var i = 0;
                        i < widget.challenge.accountOptions.length;
                        i++
                      )
                        _AccountRow(
                          option: widget.challenge.accountOptions[i],
                          showDivider: i > 0,
                          onTap: () =>
                              _pick(widget.challenge.accountOptions[i]),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.option,
    required this.showDivider,
    required this.onTap,
  });

  final AccountOption option;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSizes.symbolRowHeight),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          border: showDivider ? context.rowDivider(inset: AppSpacing.md) : null,
        ),
        child: Row(
          children: [
            Icon(CupertinoIcons.person_circle, color: palette.accent),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.username,
                    style: AppTextStyles.headline.copyWith(
                      color: palette.textPrimary,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    option.email,
                    style: AppTextStyles.label.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              CupertinoIcons.chevron_right,
              size: 16,
              color: palette.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
