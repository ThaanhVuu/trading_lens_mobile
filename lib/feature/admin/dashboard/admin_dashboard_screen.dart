import 'package:byte_trading_mobile/core/widget/app_divider.dart';
import 'package:byte_trading_mobile/feature/admin/status_text.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_alert_dialog.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/core/widget/status_badge.dart';
import 'package:byte_trading_mobile/feature/admin/dashboard/admin_dashboard_cubit.dart';
import 'package:byte_trading_mobile/feature/admin/dashboard/system_monitor.dart';
import 'package:byte_trading_mobile/feature/admin/iam/iam_repository.dart';
import 'package:byte_trading_mobile/feature/admin/sync/sync_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final user = context.select((AuthSessionCubit c) => c.state.user);

    return AppScaffold(
      backgroundColor: palette.background,
      child: SafeArea(
        bottom: false,
        child: BlocConsumer<AdminDashboardCubit, AdminDashboardState>(
          listenWhen: (prev, curr) =>
              prev.errorKey != curr.errorKey ||
              prev.actionMessage != curr.actionMessage,
          listener: (context, state) {
            if (state.errorKey != null) {
              showCupertinoDialog<void>(
                context: context,
                builder: (ctx) => NeuAlertDialog(
                  title: l10n.adminDashboardTitle,
                  message: l10n.apiError(state.errorKey!),
                  buttonText: l10n.commonOk,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.read<AdminDashboardCubit>().clearNotice();
                  },
                ),
              );
            } else if (state.actionMessage != null) {
              showCupertinoDialog<void>(
                context: context,
                builder: (ctx) => NeuAlertDialog(
                  title: l10n.adminDashboardTitle,
                  message: state.actionMessage!,
                  buttonText: l10n.commonOk,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.read<AdminDashboardCubit>().clearNotice();
                  },
                ),
              );
            }
          },
          builder: (context, state) {
            final cubit = context.read<AdminDashboardCubit>();
            final isInitialLoading =
                state.status == RequestStatus.loading &&
                state.jwks == null &&
                state.syncStatus == null &&
                state.marketOverview == null;

            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                CupertinoSliverRefreshControl(
                  onRefresh: () => cubit.loadDashboard(user),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH,
                    AppSpacing.sm,
                    AppSpacing.screenH,
                    110,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _DashboardHeader(
                        title: l10n.adminDashboardTitle,
                        subtitle: l10n.adminDashboardSubtitle,
                        username: user?.username,
                        permCount: user?.permissions.length ?? 0,
                        backLabel: l10n.profileBackToInvestor,
                        onBack: () => context.go(AppRouter.home),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (isInitialLoading)
                        const _DashboardSkeleton()
                      else ...[
                        if (user?.canReadSystem ?? false) ...[
                          SystemMonitorCard(
                            repository: getIt<SystemRepository>(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        _SystemHealthCard(state: state),
                        const SizedBox(height: AppSpacing.md),
                        _KpiGrid(
                          state: state,
                          canAccessSync: user?.canAccessSync ?? false,
                          canAccessIamUsers: user?.canAccessIamUsers ?? false,
                          canAccessIamGroups: user?.canAccessIamGroups ?? false,
                        ),
                        if (state.syncStatus != null ||
                            state.totalManagedUsers > 0 ||
                            state.totalGroups > 0) ...[
                          const SizedBox(height: AppSpacing.md),
                          _BreakdownCard(state: state),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        _QuickActionsCard(
                          state: state,
                          canExecuteSync: user?.canExecuteSync ?? false,
                          canStopSync: user?.canStopSync ?? false,
                          canAccessSync: user?.canAccessSync ?? false,
                          canAccessIam:
                              (user?.canAccessIamUsers ?? false) ||
                              (user?.canAccessIamGroups ?? false),
                          canManageThemes: user?.canManageThemes ?? false,
                          canAccessPlans: user?.canAccessPlans ?? false,
                          onRunEod: () => cubit.triggerQuickEod(user),
                          onRunNews: () => cubit.triggerQuickNews(user),
                          onStop: cubit.emergencyStop,
                        ),
                        if (state.failedRuns.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          _FailedAlertsCard(
                            failedRuns: state.failedRuns,
                            canExecuteSync: user?.canExecuteSync ?? false,
                            busy: state.actionBusy,
                            onRetryJob: (job) => cubit.retryJob(job, user),
                          ),
                        ],
                        if (state.recentRuns.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          _RecentRunsCard(runs: state.recentRuns),
                        ],
                        if (state.recentUsers.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          _RecentUsersCard(users: state.recentUsers),
                        ],
                      ],
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.title,
    required this.subtitle,
    this.username,
    required this.permCount,
    required this.backLabel,
    required this.onBack,
  });

  final String title;
  final String subtitle;
  final String? username;
  final int permCount;
  final String backLabel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quản trị${username != null ? ' · $username · $permCount quyền' : ''}',
                style: AppTextStyles.caption.copyWith(
                  color: palette.accent,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                title,
                style: AppTextStyles.title.copyWith(color: palette.textPrimary),
              ),
              Text(
                subtitle,
                style: AppTextStyles.caption.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        NeuPressable(
          height: 36,
          radius: AppRadius.pill,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          onPressed: onBack,
          child: Text(
            '◂ $backLabel',
            style: AppTextStyles.label.copyWith(
              color: palette.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        NeuSkeleton(height: 84),
        SizedBox(height: AppSpacing.md),
        NeuSkeleton(height: 168),
        SizedBox(height: AppSpacing.md),
        NeuSkeleton(height: 120),
      ],
    );
  }
}

class _SystemHealthCard extends StatelessWidget {
  const _SystemHealthCard({required this.state});

  final AdminDashboardState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final jwksOk = state.jwks != null && state.jwks!.keyCount > 0;
    final marketDate =
        state.syncStatus?.latestDailyOhlcDate ??
        state.marketOverview?.tradingDate;

    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.adminDashboardSystemHealth,
            style: AppTextStyles.headline.copyWith(
              color: palette.textPrimary,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _HealthPill(
                  label: 'Đăng nhập',
                  value: jwksOk ? 'Hoạt động' : 'Mất kết nối',
                  tone: jwksOk ? StatusTone.success : StatusTone.danger,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _HealthPill(
                  label: 'Giá mới nhất',
                  value: MarketFormat.isoDate(marketDate),
                  tone: marketDate != null
                      ? StatusTone.info
                      : StatusTone.neutral,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _HealthPill(
                  label: 'Giá trực tiếp',
                  value: state.wsConnected ? 'Đang nối' : 'Chưa nối',
                  tone: state.wsConnected
                      ? StatusTone.success
                      : StatusTone.neutral,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HealthPill extends StatelessWidget {
  const _HealthPill({
    required this.label,
    required this.value,
    required this.tone,
  });

  final String label;
  final String value;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return NeuInset(
      depth: 2,
      radius: AppRadius.sm,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: palette.textSecondary,
              fontSize: 10,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          StatusBadge(label: value, tone: tone),
        ],
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({
    required this.state,
    required this.canAccessSync,
    required this.canAccessIamUsers,
    required this.canAccessIamGroups,
  });

  final AdminDashboardState state;
  final bool canAccessSync;
  final bool canAccessIamUsers;
  final bool canAccessIamGroups;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final symbolCount =
        state.syncStatus?.symbolCount ??
        state.marketOverview?.marketBreadth.overall.listedSymbols ??
        0;
    final latestRuns = state.syncStatus?.latestRuns ?? const {};
    var completedCount = 0;
    var failedCount = 0;
    var latestRowsSum = 0;
    for (final run in latestRuns.values) {
      final st = run.status.toUpperCase();
      if (st == 'COMPLETED' || st == 'SUCCESS') completedCount++;
      if (st == 'FAILED' || st == 'ERROR') failedCount++;
      latestRowsSum += run.rowsAffected;
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                title: 'Số mã cổ phiếu',
                value: MarketFormat.price(symbolCount),
                subtitle:
                    'Giá đến ${MarketFormat.isoDate(state.syncStatus?.latestDailyOhlcDate ?? state.marketOverview?.tradingDate)}',
                accent: palette.textPrimary,
                onTap: () => context.go(AppRouter.adminSync),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _KpiTile(
                title: 'Đồng bộ dữ liệu',
                value: canAccessSync
                    ? (state.syncStatus?.running == true
                          ? 'Đang chạy'
                          : '$completedCount/${SyncJobType.values.length} xong')
                    : '—',
                subtitle: canAccessSync
                    ? (failedCount > 0
                          ? '$failedCount lỗi · ${MarketFormat.compactVolume(latestRowsSum)} dòng'
                          : '${MarketFormat.compactVolume(latestRowsSum)} dòng gần nhất')
                    : 'Không có quyền',
                accent: state.syncStatus?.running == true
                    ? palette.statusInfo
                    : failedCount > 0
                    ? palette.danger
                    : palette.statusSuccess,
                onTap: () => context.go(AppRouter.adminSync),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                title: 'Người dùng',
                value: canAccessIamUsers
                    ? state.totalManagedUsers.toString()
                    : '—',
                subtitle: canAccessIamUsers
                    ? '${state.activeUsersCount} hoạt động · ${state.lockedUsersCount} bị khóa'
                    : 'Không có quyền',
                accent: palette.accent,
                onTap: () => context.go(AppRouter.adminIam),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _KpiTile(
                title: 'Nhóm quyền',
                value: canAccessIamGroups ? state.totalGroups.toString() : '—',
                subtitle: canAccessIamGroups
                    ? '${state.activeGroupsCount} hoạt động · ${state.totalPermissionsCatalog} quyền'
                    : 'Không có quyền',
                accent: palette.statusInfo,
                onTap: () => context.go(AppRouter.adminIam),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.accent,
    this.onTap,
  });

  final String title;
  final String value;
  final String subtitle;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: NeuSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              value,
              style: AppTextStyles.title.copyWith(
                color: accent,
                fontSize: 22,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.state});

  final AdminDashboardState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final totalJobs = SyncJobType.values.length;
    final latestRuns = state.syncStatus?.latestRuns ?? const {};

    var ok = 0;
    var running = 0;
    var failed = 0;
    for (final job in SyncJobType.values) {
      final run = latestRuns[job.code];
      if (state.syncStatus?.running == true &&
          state.syncStatus?.currentJob == job.code) {
        running++;
      } else if (run != null) {
        final st = run.status.toUpperCase();
        if (st == 'COMPLETED' || st == 'SUCCESS') {
          ok++;
        } else if (st == 'FAILED' || st == 'ERROR') {
          failed++;
        } else if (st == 'RUNNING') {
          running++;
        }
      }
    }
    final idle = (totalJobs - ok - running - failed).clamp(0, totalJobs);

    final userTotal = state.activeUsersCount + state.lockedUsersCount;

    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.syncStatus != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.adminDashboardSyncHealth,
                  style: AppTextStyles.label.copyWith(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '$ok/$totalJobs xong',
                  style: AppTextStyles.labelNumber.copyWith(
                    color: palette.statusSuccess,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            NeuInset(
              height: 12,
              depth: 2,
              radius: AppRadius.pill,
              padding: const EdgeInsets.all(2),
              child: ClipRRect(
                borderRadius: AppRadius.pillAll,
                child: Row(
                  children: [
                    if (ok > 0)
                      Expanded(
                        flex: ok,
                        child: Container(color: palette.statusSuccess),
                      ),
                    if (running > 0)
                      Expanded(
                        flex: running,
                        child: Container(color: palette.statusInfo),
                      ),
                    if (failed > 0)
                      Expanded(
                        flex: failed,
                        child: Container(color: palette.danger),
                      ),
                    if (idle > 0)
                      Expanded(
                        flex: idle,
                        child: Container(color: palette.outline),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Hoàn tất: $ok · Đang chạy: $running · Lỗi: $failed · Chưa chạy: $idle',
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
          if (state.syncStatus != null && userTotal > 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: const AppDivider(),
            ),
          if (userTotal > 0) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.adminDashboardIamHealth,
                  style: AppTextStyles.label.copyWith(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${state.activeUsersCount} / $userTotal hoạt động',
                  style: AppTextStyles.labelNumber.copyWith(
                    color: palette.statusSuccess,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            NeuInset(
              height: 12,
              depth: 2,
              radius: AppRadius.pill,
              padding: const EdgeInsets.all(2),
              child: ClipRRect(
                borderRadius: AppRadius.pillAll,
                child: Row(
                  children: [
                    if (state.activeUsersCount > 0)
                      Expanded(
                        flex: state.activeUsersCount,
                        child: Container(color: palette.statusSuccess),
                      ),
                    if (state.lockedUsersCount > 0)
                      Expanded(
                        flex: state.lockedUsersCount,
                        child: Container(color: palette.danger),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickActionsCard extends StatelessWidget {
  const _QuickActionsCard({
    required this.state,
    required this.canExecuteSync,
    required this.canStopSync,
    required this.canAccessSync,
    required this.canAccessIam,
    required this.canManageThemes,
    required this.canAccessPlans,
    required this.onRunEod,
    required this.onRunNews,
    required this.onStop,
  });

  final AdminDashboardState state;
  final bool canExecuteSync;
  final bool canStopSync;
  final bool canAccessSync;
  final bool canAccessIam;
  final bool canManageThemes;
  final bool canAccessPlans;
  final VoidCallback onRunEod;
  final VoidCallback onRunNews;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final isRunning = state.syncStatus?.running == true;

    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.adminDashboardQuickActions,
            style: AppTextStyles.headline.copyWith(
              color: palette.textPrimary,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (isRunning ? canStopSync : canExecuteSync) ...[
            if (isRunning)
              NeuPressable(
                height: 44,
                radius: AppRadius.pill,
                onPressed: state.actionBusy ? null : onStop,
                child: Text(
                  '■ ${l10n.adminSyncStop} (${syncJobText(state.syncStatus?.currentJob)})',
                  style: AppTextStyles.label.copyWith(
                    color: palette.danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: NeuPressable(
                      height: 44,
                      radius: AppRadius.pill,
                      onPressed: state.actionBusy ? null : onRunEod,
                      child: Text(
                        '▶ ${l10n.adminSyncRunEod}',
                        style: AppTextStyles.label.copyWith(
                          color: palette.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: NeuPressable(
                      height: 44,
                      radius: AppRadius.pill,
                      onPressed: state.actionBusy ? null : onRunNews,
                      child: Text(
                        '↻ ${l10n.adminSyncRunNews}',
                        style: AppTextStyles.label.copyWith(
                          color: palette.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
          Row(
            children: [
              if (canAccessSync)
                Expanded(
                  child: NeuPressable(
                    height: 40,
                    radius: AppRadius.pill,
                    onPressed: () => context.go(AppRouter.adminSync),
                    child: Text(
                      'Đồng bộ chi tiết ▸',
                      style: AppTextStyles.caption.copyWith(
                        color: palette.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              if (canAccessSync && canAccessIam)
                const SizedBox(width: AppSpacing.sm),
              if (canAccessIam)
                Expanded(
                  child: NeuPressable(
                    height: 40,
                    radius: AppRadius.pill,
                    onPressed: () => context.go(AppRouter.adminIam),
                    child: Text(
                      'Cây phân quyền ▸',
                      style: AppTextStyles.caption.copyWith(
                        color: palette.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (canAccessPlans) ...[
            const SizedBox(height: AppSpacing.sm),
            NeuPressable(
              height: 40,
              radius: AppRadius.pill,
              onPressed: () => context.push(AppRouter.adminPlans),
              child: Text(
                '${l10n.plansTitle} ▸',
                style: AppTextStyles.caption.copyWith(
                  color: palette.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          if (canManageThemes) ...[
            const SizedBox(height: AppSpacing.sm),
            NeuPressable(
              height: 40,
              radius: AppRadius.pill,
              onPressed: () => context.push(AppRouter.adminThemes),
              child: Text(
                '${l10n.themesTitle} ▸',
                style: AppTextStyles.caption.copyWith(
                  color: palette.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FailedAlertsCard extends StatelessWidget {
  const _FailedAlertsCard({
    required this.failedRuns,
    required this.canExecuteSync,
    required this.busy,
    required this.onRetryJob,
  });

  final List<SyncRun> failedRuns;
  final bool canExecuteSync;
  final bool busy;
  final ValueChanged<String> onRetryJob;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return NeuSectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.exclamationmark_triangle_fill,
                  size: 16,
                  color: palette.danger,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Đồng bộ bị lỗi (${failedRuns.length})',
                  style: AppTextStyles.headline.copyWith(
                    color: palette.danger,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          for (final run in failedRuns)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                border: context.rowDivider(inset: AppSpacing.md),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          syncJobText(run.job),
                          style: AppTextStyles.label.copyWith(
                            color: palette.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (run.errorMessage != null &&
                            run.errorMessage!.isNotEmpty)
                          Text(
                            run.errorMessage!,
                            style: AppTextStyles.caption.copyWith(
                              color: palette.textSecondary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  if (canExecuteSync)
                    CupertinoButton(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      onPressed: busy ? null : () => onRetryJob(run.job),
                      child: Icon(
                        CupertinoIcons.arrow_clockwise_circle_fill,
                        color: palette.accent,
                        size: 22,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RecentRunsCard extends StatelessWidget {
  const _RecentRunsCard({required this.runs});

  final List<SyncRun> runs;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    return NeuSectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              l10n.adminDashboardRecentRuns,
              style: AppTextStyles.headline.copyWith(
                color: palette.textPrimary,
                fontSize: 15,
              ),
            ),
          ),
          for (final run in runs.take(6))
            Container(
              constraints: const BoxConstraints(
                minHeight: AppSizes.symbolRowHeight,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                border: context.rowDivider(inset: AppSpacing.md),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          syncJobText(run.job),
                          style: AppTextStyles.label.copyWith(
                            color: palette.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${MarketFormat.compactVolume(run.rowsAffected)} dòng · ${MarketFormat.dateTime(run.startedAt)}',
                          style: AppTextStyles.caption.copyWith(
                            color: palette.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(
                    label: syncStatusText(run.status),
                    tone: _syncTone(run.status),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static StatusTone _syncTone(String status) {
    return switch (status.toUpperCase()) {
      'COMPLETED' || 'SUCCESS' => StatusTone.success,
      'RUNNING' => StatusTone.info,
      'FAILED' || 'ERROR' => StatusTone.danger,
      'STOPPED' || 'SKIPPED' => StatusTone.warning,
      _ => StatusTone.neutral,
    };
  }
}

class _RecentUsersCard extends StatelessWidget {
  const _RecentUsersCard({required this.users});

  final List<ManagedUserSummary> users;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    return NeuSectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              l10n.adminDashboardRecentUsers,
              style: AppTextStyles.headline.copyWith(
                color: palette.textPrimary,
                fontSize: 15,
              ),
            ),
          ),
          for (final u in users)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => context.go(AppRouter.adminIam),
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.symbolRowHeight,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  border: context.rowDivider(inset: AppSpacing.md),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            u.username,
                            style: AppTextStyles.label.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            u.email,
                            style: AppTextStyles.caption.copyWith(
                              color: palette.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: accountStatusText(u.status),
                      tone: u.isActive ? StatusTone.success : StatusTone.danger,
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
