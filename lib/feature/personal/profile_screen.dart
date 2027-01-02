import 'package:collection/collection.dart';
import 'package:byte_trading_mobile/core/widget/lens/lens_ground.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_painter.dart';
import 'package:byte_trading_mobile/feature/admin/status_text.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_box.dart';
import 'package:byte_trading_mobile/core/widget/liquid_glass/glass_surface.dart';
import 'package:byte_trading_mobile/core/theme/app_style.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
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
import 'package:byte_trading_mobile/core/widget/tab_title.dart';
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

    return AppScaffold(
      backgroundColor: palette.background,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            AppSpacing.sm,
            AppSpacing.screenH,
            110,
          ),
          children: [
            TabTitle(l10n.profileTitle),
            const SizedBox(height: AppSpacing.sm),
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
                        // Tài khoản thường đang hoạt động thì không cần nhãn.
                        if (user.canAccessAdmin || user.status != 'ACTIVE')
                          StatusBadge(
                            label: accountStatusText(user.status),
                            tone: user.status == 'ACTIVE'
                                ? StatusTone.success
                                : StatusTone.danger,
                          ),
                      ],
                    ),
                    if (user.canAccessAdmin &&
                        user.permissionGroups.isNotEmpty) ...[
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
              _Menu([
                (
                  icon: CupertinoIcons.star_circle,
                  label: l10n.plansTitle,
                  onTap: () => context.push(AppRouter.plans),
                ),
                (
                  icon: CupertinoIcons.briefcase,
                  label: l10n.portfolioTitle,
                  onTap: () => context.push(AppRouter.portfolio),
                ),
                (
                  icon: CupertinoIcons.book,
                  label: l10n.learnTitle,
                  onTap: () => context.push(AppRouter.learn),
                ),
                (
                  icon: CupertinoIcons.device_phone_portrait,
                  label: l10n.devicesTitle,
                  onTap: () => context.push(AppRouter.devices),
                ),
                (
                  icon: CupertinoIcons.lock,
                  label: l10n.passwordChange,
                  onTap: () => context.push(AppRouter.changePassword),
                ),
              ]),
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
                      fill: palette.accent,
                      height: AppSizes.buttonHeight,
                      radius: AppRadius.pill,
                      onPressed: () => context.push(AppRouter.login),
                      child: Text(
                        l10n.loginTextButton,
                        style: AppTextStyles.headline.copyWith(
                          color: palette.onAccent,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _Menu([
                (
                  icon: CupertinoIcons.star_circle,
                  label: l10n.plansTitle,
                  onTap: () => context.push(AppRouter.plans),
                ),
                (
                  icon: CupertinoIcons.book,
                  label: l10n.learnTitle,
                  onTap: () => context.push(AppRouter.learn),
                ),
              ]),
            ],
            const SizedBox(height: AppSpacing.lg),
            NeuSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.profileStyle,
                    style: AppTextStyles.label.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final (i, pair)
                      in AppStyle.values.slices(2).indexed) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        for (final (j, style) in pair.indexed) ...[
                          if (j > 0) const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: _StyleOption(
                              style: style,
                              label: switch (style) {
                                AppStyle.neumorphic => l10n.profileStyleNeu,
                                AppStyle.glass => l10n.profileStyleGlass,
                                AppStyle.frost => l10n.profileStyleFrost,
                                AppStyle.lens => l10n.profileStyleLens,
                                AppStyle.tradingView =>
                                  l10n.profileStyleTradingView,
                                AppStyle.ssi => l10n.profileStyleSsi,
                              },
                              selected: style == settingsState.style,
                              onTap: () => context
                                  .read<AppSettingsCubit>()
                                  .setStyle(style),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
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
                onPressed: () => _logoutAll(context),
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

Future<void> _logoutAll(BuildContext context) async {
  final l10n = context.l10n;
  final confirmed = await showCupertinoDialog<bool>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: Text(l10n.authLogoutAllTitle),
      content: Text(l10n.authLogoutAllMessage),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l10n.devicesCancel),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l10n.authLogout),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final done = await context.read<AuthSessionCubit>().logout(allDevices: true);
  if (!context.mounted) return;
  if (done) {
    context.go(AppRouter.login);
    return;
  }
  await showCupertinoDialog<void>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      content: Text(l10n.authLogoutAllFailed),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

/// Các mục đi tới màn khác, xếp hàng phẳng trong một thẻ.
class _Menu extends StatelessWidget {
  const _Menu(this.items);

  final List<({IconData icon, String label, VoidCallback onTap})> items;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return NeuSectionCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        children: [
          for (final (i, item) in items.indexed)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: item.onTap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 52),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                decoration: BoxDecoration(
                  border: i > 0 ? context.rowDivider() : null,
                ),
                child: Row(
                  children: [
                    Icon(item.icon, color: palette.accent, size: 20),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        item.label,
                        style: AppTextStyles.body.copyWith(
                          color: palette.textPrimary,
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
            ),
        ],
      ),
    );
  }
}

/// Ô chọn kiểu giao diện, tự vẽ bằng chính kiểu đó để xem trước.
class _StyleOption extends StatelessWidget {
  const _StyleOption({
    required this.style,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppStyle style;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            Container(
              height: 92,
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: selected ? palette.accent : palette.outline,
                  width: selected ? 2 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: AppStyleScope(
                  style: style,
                  child: const _StylePreview(),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (selected) ...[
                  Icon(
                    CupertinoIcons.checkmark_circle_fill,
                    size: 16,
                    color: palette.accent,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(
                      color: selected ? palette.accent : palette.textSecondary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StylePreview extends StatelessWidget {
  const _StylePreview();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    Widget bar(double width, Color color) => Container(
      width: width,
      height: 6,
      decoration: BoxDecoration(color: color, borderRadius: AppRadius.pillAll),
    );
    final content = Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: NeuBox(
        depth: 4,
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            bar(44, palette.textPrimary),
            const SizedBox(height: AppSpacing.sm),
            bar(28, context.market.up),
            const SizedBox(height: AppSpacing.sm),
            NeuInset(
              height: 10,
              depth: 2,
              radius: AppRadius.pill,
              child: const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
    if (context.isFrost) return FrostGround(child: content);
    if (context.isLens) return LensGround(child: content);
    return context.isGlass
        ? GlassBackground(child: content)
        : ColoredBox(color: palette.background, child: content);
  }
}
