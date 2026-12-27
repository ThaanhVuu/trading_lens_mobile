import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/settings/app_settings_cubit.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_segmented_groove.dart';
import 'package:byte_trading_mobile/core/widget/status_badge.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final authState = context.watch<AuthSessionCubit>().state;
    final settingsState = context.watch<AppSettingsCubit>().state;
    final user = authState.user;

    return CupertinoPageScaffold(
      backgroundColor: palette.background,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            AppSpacing.md,
            AppSpacing.screenH,
            110,
          ),
          children: [
            Text(
              l10n.profileTitle,
              style: AppTextStyles.title.copyWith(color: palette.textPrimary),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (user != null) ...[
              NeuSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          CupertinoIcons.person_crop_circle_fill,
                          size: 40,
                          color: palette.accent,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.username,
                                style: AppTextStyles.headline.copyWith(
                                  color: palette.textPrimary,
                                ),
                              ),
                              Text(
                                user.email,
                                style: AppTextStyles.label.copyWith(
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusBadge(
                          label: user.status,
                          tone: user.status == 'ACTIVE'
                              ? StatusTone.success
                              : StatusTone.danger,
                        ),
                      ],
                    ),
                    if (user.permissionGroups.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final g in user.permissionGroups)
                            StatusBadge(label: g.name, tone: StatusTone.info),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              NeuPressable(
                height: 52,
                radius: AppRadius.md,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                onPressed: () => context.push(AppRouter.portfolio),
                child: Row(
                  children: [
                    Icon(
                      CupertinoIcons.briefcase,
                      color: palette.accent,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        l10n.portfolioTitle,
                        style: AppTextStyles.headline.copyWith(
                          color: palette.textPrimary,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Icon(
                      CupertinoIcons.chevron_right,
                      color: palette.textSecondary,
                      size: 16,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              NeuPressable(
                height: 52,
                radius: AppRadius.md,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                onPressed: () => context.push(AppRouter.devices),
                child: Row(
                  children: [
                    Icon(
                      CupertinoIcons.device_phone_portrait,
                      color: palette.accent,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        l10n.devicesTitle,
                        style: AppTextStyles.headline.copyWith(
                          color: palette.textPrimary,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Icon(
                      CupertinoIcons.chevron_right,
                      color: palette.textSecondary,
                      size: 16,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              NeuPressable(
                height: 52,
                radius: AppRadius.md,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                onPressed: () => context.push(AppRouter.changePassword),
                child: Row(
                  children: [
                    Icon(CupertinoIcons.lock, color: palette.accent, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        l10n.passwordChange,
                        style: AppTextStyles.headline.copyWith(
                          color: palette.textPrimary,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Icon(
                      CupertinoIcons.chevron_right,
                      color: palette.textSecondary,
                      size: 16,
                    ),
                  ],
                ),
              ),
              if (user.canAccessAdmin) ...[
                const SizedBox(height: AppSpacing.lg),
                NeuPressable(
                  height: 52,
                  radius: AppRadius.md,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  onPressed: () => context.go(AppRouter.adminDashboard),
                  child: Row(
                    children: [
                      Icon(
                        CupertinoIcons.shield_lefthalf_fill,
                        color: palette.accent,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.profileAdminConsole,
                          style: AppTextStyles.headline.copyWith(
                            color: palette.accent,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Icon(
                        CupertinoIcons.chevron_right,
                        color: palette.accent,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ],
            ] else ...[
              NeuSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.authGuestPrompt,
                      style: AppTextStyles.body.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    NeuPressable(
                      height: AppSizes.buttonHeight,
                      radius: AppRadius.pill,
                      onPressed: () => context.push(AppRouter.login),
                      child: Text(
                        l10n.loginTextButton,
                        style: AppTextStyles.headline.copyWith(
                          color: palette.accent,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            NeuSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.profileAppearance,
                    style: AppTextStyles.label.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  NeuSegmentedGroove<AppThemePreference>(
                    items: AppThemePreference.values,
                    selected: settingsState.themePreference,
                    onChanged: (pref) =>
                        context.read<AppSettingsCubit>().setTheme(pref),
                    labelBuilder: (pref) => switch (pref) {
                      AppThemePreference.dark => l10n.profileThemeDark,
                      AppThemePreference.light => l10n.profileThemeLight,
                      AppThemePreference.system => l10n.profileThemeSystem,
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.profileLanguage,
                    style: AppTextStyles.label.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  NeuSegmentedGroove<String>(
                    items: const ['vi', 'en'],
                    selected: settingsState.localeCode,
                    onChanged: (code) =>
                        context.read<AppSettingsCubit>().setLocale(code),
                    labelBuilder: (code) =>
                        code == 'vi' ? 'Tiếng Việt' : 'English',
                  ),
                ],
              ),
            ),
            if (user != null) ...[
              const SizedBox(height: AppSpacing.lg),
              NeuPressable(
                height: AppSizes.buttonHeight,
                radius: AppRadius.pill,
                onPressed: () async {
                  await context.read<AuthSessionCubit>().logout();
                  if (context.mounted) context.go(AppRouter.login);
                },
                child: Text(
                  l10n.authLogout,
                  style: AppTextStyles.headline.copyWith(
                    color: palette.textPrimary,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              CupertinoButton(
                onPressed: () async {
                  await context.read<AuthSessionCubit>().logout(
                    allDevices: true,
                  );
                  if (context.mounted) context.go(AppRouter.login);
                },
                child: Text(
                  l10n.authLogoutAll,
                  style: AppTextStyles.body.copyWith(
                    color: palette.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
