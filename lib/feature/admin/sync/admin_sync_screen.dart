import 'package:byte_trading_mobile/core/widget/app_divider.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_switch.dart';
import 'package:byte_trading_mobile/feature/admin/status_text.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_alert_dialog.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_bottom_sheet.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/core/widget/status_badge.dart';
import 'package:byte_trading_mobile/feature/admin/sync/ml_jobs_card.dart';
import 'package:byte_trading_mobile/feature/admin/sync/sync_cubit.dart';
import 'package:byte_trading_mobile/feature/admin/sync/sync_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AdminSyncScreen extends StatelessWidget {
  const AdminSyncScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SyncCubit>(
      create: (_) => SyncCubit(SyncRepository(getIt<Dio>()))..loadAll(),
      child: const _AdminSyncView(),
    );
  }
}

class _AdminSyncView extends StatelessWidget {
  const _AdminSyncView();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final user = context.select((AuthSessionCubit c) => c.state.user);
    final canExecute = user?.canExecuteSync ?? false;
    final canStop = user?.canStopSync ?? false;
    final bottomPad = MediaQuery.paddingOf(context).bottom + 96;

    return AppScaffold(
      backgroundColor: palette.background,
      child: SafeArea(
        bottom: false,
        child: BlocConsumer<SyncCubit, SyncState>(
          listenWhen: (prev, curr) =>
              prev.actionError != curr.actionError ||
              prev.actionMessage != curr.actionMessage,
          listener: (context, state) {
            if (state.actionError != null) {
              _showErrorDialog(
                context,
                title: 'Không thể thực hiện',
                message: _formatError(l10n, state.actionError!),
              );
              context.read<SyncCubit>().clearActionFeedback();
            } else if (state.actionMessage != null) {
              // Banner inside list renders transient feedback cleanly.
            }
          },
          builder: (context, state) {
            final cubit = context.read<SyncCubit>();
            return CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                CupertinoSliverRefreshControl(
                  onRefresh: () => cubit.loadAll(silent: true),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screenH,
                    AppSpacing.sm,
                    AppSpacing.screenH,
                    bottomPad,
                  ),
                  sliver: SliverList.list(
                    children: [
                      _Header(
                        title: 'Đồng bộ dữ liệu',
                        onBack: () => context.go('/home'),
                        onRefresh: state.loading ? null : () => cubit.loadAll(),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (state.actionMessage != null) ...[
                        _FeedbackBanner(
                          message: state.actionMessage!,
                          tone: StatusTone.success,
                          onDismiss: cubit.clearActionFeedback,
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      if (state.loading && state.status == null)
                        const _LoadingSkeleton()
                      else if (state.error != null && state.status == null)
                        NeuErrorView(
                          message: _formatError(l10n, state.error!),
                          onRetry: () => cubit.loadAll(),
                        )
                      else ...[
                        _SummaryCard(status: state.status, jwks: state.jwks),
                        const SizedBox(height: AppSpacing.lg),
                        if (user?.canReadMl ?? false)
                          MlJobsCard(
                            repository: MlJobsRepository(getIt<Dio>()),
                            canExecute: user?.canExecuteMl ?? false,
                          ),
                        if (canExecute || canStop && state.isRunning) ...[
                          const SizedBox(height: AppSpacing.lg),
                          _QuickActionsSection(
                            state: state,
                            cubit: cubit,
                            canExecute: canExecute,
                            canStop: canStop,
                            onCustom: () => _openCustomSheet(context, cubit),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        _JobsSection(
                          status: state.status,
                          canExecute: canExecute,
                          busy: state.submitting || state.isRunning,
                          onRunJob: cubit.runSingleJob,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _AuditRunsSection(runs: state.runs),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _formatError(AppLocalizations l10n, ApiException error) {
    final localized = l10n.apiError(error.l10nKey);
    if (error.code == ApiException.network ||
        error.code == ApiException.unknown) {
      return localized;
    }
    return localized.isNotEmpty ? localized : error.code;
  }

  void _showErrorDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    final l10n = AppLocalizations.of(context);
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => NeuAlertDialog(
        title: title,
        message: message,
        buttonText: l10n.commonOk,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
    );
  }

  void _openCustomSheet(BuildContext context, SyncCubit cubit) {
    showNeuBottomSheet<void>(
      context: context,
      title: 'Đồng bộ tùy chỉnh',
      builder: (sheetContext) => _CustomSyncSheet(
        onSubmit:
            ({
              required List<String> jobs,
              String? from,
              String? to,
              List<String>? symbols,
              List<String>? indexes,
              required bool async,
            }) {
              Navigator.of(sheetContext).pop();
              cubit.runCustom(
                jobs: jobs,
                from: from,
                to: to,
                symbols: symbols,
                indexes: indexes,
                async: async,
              );
            },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.onBack, this.onRefresh});

  final String title;
  final VoidCallback onBack;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        NeuPressable(
          width: AppSizes.minTouch,
          height: AppSizes.minTouch,
          radius: AppRadius.pill,
          depth: 3,
          semanticLabel: 'Quay lại',
          onPressed: onBack,
          child: Icon(
            CupertinoIcons.chevron_left,
            size: 20,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.title.copyWith(
              fontSize: 18,
              color: palette.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        NeuPressable(
          width: AppSizes.minTouch,
          height: AppSizes.minTouch,
          radius: AppRadius.pill,
          depth: 3,
          semanticLabel: 'Tải lại',
          onPressed: onRefresh,
          child: Icon(CupertinoIcons.refresh, size: 18, color: palette.accent),
        ),
      ],
    );
  }
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({
    required this.message,
    required this.tone,
    required this.onDismiss,
  });

  final String message;
  final StatusTone tone;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = switch (tone) {
      StatusTone.success => palette.statusSuccess,
      StatusTone.warning => palette.statusWarning,
      StatusTone.info => palette.statusInfo,
      StatusTone.danger => palette.danger,
      StatusTone.neutral => palette.textSecondary,
    };

    return NeuInset(
      depth: 2,
      radius: AppRadius.md,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Icon(CupertinoIcons.check_mark_circled, size: 18, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.label.copyWith(color: palette.textPrimary),
            ),
          ),
          CupertinoButton(
            padding: const EdgeInsets.all(AppSpacing.xs),
            minimumSize: const Size(28, 28),
            onPressed: onDismiss,
            child: Icon(
              CupertinoIcons.xmark,
              size: 14,
              color: palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        NeuSkeleton(height: 140),
        SizedBox(height: AppSpacing.lg),
        NeuSkeleton(height: 96),
        SizedBox(height: AppSpacing.lg),
        NeuSkeleton(height: 240),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.status, required this.jwks});

  final SyncStatus? status;
  final JwksInfo? jwks;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isRunning = status?.running == true;

    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Tổng quan dữ liệu',
                  style: AppTextStyles.headline.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
              ),
              StatusBadge(
                label: isRunning
                    ? (status?.stopRequested == true
                          ? 'Đang dừng'
                          : 'Đang chạy')
                    : 'Sẵn sàng',
                tone: isRunning
                    ? (status?.stopRequested == true
                          ? StatusTone.warning
                          : StatusTone.info)
                    : StatusTone.success,
              ),
            ],
          ),
          if (isRunning && status?.currentJob != null) ...[
            const SizedBox(height: AppSpacing.sm),
            NeuInset(
              depth: 2,
              radius: AppRadius.sm,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  const CupertinoActivityIndicator(radius: 8),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Đang chạy: ${syncJobText(status!.currentJob)}',
                      style: AppTextStyles.label.copyWith(
                        color: palette.statusInfo,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          _MetricRow(
            label: 'Giá ngày mới nhất',
            value: _formatDateString(status?.latestDailyOhlcDate),
          ),
          const AppDivider(),
          _MetricRow(
            label: 'Chỉ số mới nhất',
            value: _formatDateString(status?.latestIndexDate),
          ),
          const AppDivider(),
          _MetricRow(
            label: 'Phiên giao dịch mới nhất',
            value: _formatDateString(status?.latestSessionDate),
          ),
          const AppDivider(),
          _MetricRow(
            label: 'Số mã cổ phiếu',
            value: MarketFormat.price(status?.symbolCount ?? 0),
          ),
          const AppDivider(),
          _MetricRow(
            label: 'Khóa đăng nhập đang dùng',
            value: jwks?.activeKid ?? '—',
          ),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      height: 36,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.body.copyWith(color: palette.textSecondary),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              value,
              style: AppTextStyles.bodyNumber.copyWith(
                color: palette.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionsSection extends StatelessWidget {
  const _QuickActionsSection({
    required this.state,
    required this.cubit,
    required this.canExecute,
    required this.canStop,
    required this.onCustom,
  });

  final SyncState state;
  final SyncCubit cubit;
  final bool canExecute;
  final bool canStop;
  final VoidCallback onCustom;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final disabled = state.submitting || state.isRunning;

    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Thao tác nhanh',
            style: AppTextStyles.headline.copyWith(color: palette.textPrimary),
          ),
          if (canExecute) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _ActionPill(
                  label: 'Giá cuối ngày',
                  icon: CupertinoIcons.chart_bar_alt_fill,
                  color: palette.accent,
                  onPressed: disabled ? null : cubit.runClusterEod,
                ),
                _ActionPill(
                  label: 'Giá theo phút',
                  icon: CupertinoIcons.time,
                  color: palette.statusInfo,
                  onPressed: disabled ? null : cubit.runClusterMinutes,
                ),
                _ActionPill(
                  label: 'Chạy dữ liệu gốc',
                  icon: CupertinoIcons.square_stack_3d_up,
                  color: palette.statusSuccess,
                  onPressed: disabled ? null : cubit.runClusterReference,
                ),
                _ActionPill(
                  label: 'Tải tin tức',
                  icon: CupertinoIcons.news,
                  color: palette.statusWarning,
                  onPressed: disabled ? null : cubit.runClusterNews,
                ),
                _ActionPill(
                  label: 'Tùy chỉnh',
                  icon: CupertinoIcons.slider_horizontal_3,
                  color: palette.textPrimary,
                  onPressed: state.submitting ? null : onCustom,
                ),
              ],
            ),
          ],
          if (canStop && state.isRunning) ...[
            const SizedBox(height: AppSpacing.md),
            NeuPressable(
              width: double.infinity,
              height: AppSizes.buttonHeight,
              radius: AppRadius.pill,
              depth: 4,
              onPressed: state.stopping ? null : cubit.stop,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.stop_circle_fill,
                    size: 18,
                    color: palette.danger,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    state.stopping ? 'Đang gửi lệnh dừng...' : 'Dừng khẩn',
                    style: AppTextStyles.headline.copyWith(
                      fontSize: 14,
                      color: palette.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return NeuPressable(
      height: 40,
      radius: AppRadius.pill,
      depth: 3,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTextStyles.label.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _JobsSection extends StatelessWidget {
  const _JobsSection({
    required this.status,
    required this.canExecute,
    required this.busy,
    required this.onRunJob,
  });

  final SyncStatus? status;
  final bool canExecute;
  final bool busy;
  final ValueChanged<String> onRunJob;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final latestRuns = status?.latestRuns ?? const {};

    return NeuSectionCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              'Các loại dữ liệu (${SyncJobType.values.length})',
              style: AppTextStyles.headline.copyWith(
                color: palette.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < SyncJobType.values.length; i++) ...[
            if (i > 0) const AppDivider(),
            _JobRow(
              jobType: SyncJobType.values[i],
              latestRun: latestRuns[SyncJobType.values[i].code],
              isCurrent:
                  status?.running == true &&
                  status?.currentJob == SyncJobType.values[i].code,
              canExecute: canExecute,
              busy: busy,
              onRun: () => onRunJob(SyncJobType.values[i].code),
            ),
          ],
        ],
      ),
    );
  }
}

class _JobRow extends StatelessWidget {
  const _JobRow({
    required this.jobType,
    required this.latestRun,
    required this.isCurrent,
    required this.canExecute,
    required this.busy,
    required this.onRun,
  });

  final SyncJobType jobType;
  final SyncRun? latestRun;
  final bool isCurrent;
  final bool canExecute;
  final bool busy;
  final VoidCallback onRun;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final rawStatus = isCurrent ? 'RUNNING' : (latestRun?.status ?? 'IDLE');
    final (badgeLabel, badgeTone) = _mapRunStatus(rawStatus);
    final timestamp = latestRun?.finishedAt ?? latestRun?.startedAt;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      jobType.label,
                      style: AppTextStyles.bodyNumber.copyWith(
                        color: palette.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    StatusBadge(label: badgeLabel, tone: badgeTone),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  jobType.description,
                  style: AppTextStyles.caption.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  latestRun == null
                      ? 'Chưa có lượt chạy'
                      : '${MarketFormat.price(latestRun!.rowsAffected)} dòng • ${MarketFormat.dateTime(timestamp)}',
                  style: AppTextStyles.labelNumber.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                if (latestRun?.errorMessage != null &&
                    latestRun!.errorMessage!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    latestRun!.errorMessage!,
                    style: AppTextStyles.caption.copyWith(
                      color: palette.danger,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (canExecute) ...[
            const SizedBox(width: AppSpacing.sm),
            CupertinoButton(
              padding: const EdgeInsets.all(AppSpacing.sm),
              minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
              onPressed: busy ? null : onRun,
              child: Icon(
                CupertinoIcons.arrow_clockwise,
                size: 20,
                color: busy
                    ? palette.textSecondary.withValues(alpha: 0.4)
                    : palette.accent,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AuditRunsSection extends StatelessWidget {
  const _AuditRunsSection({required this.runs});

  final List<SyncRun> runs;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return NeuSectionCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              'Lịch sử đồng bộ gần đây',
              style: AppTextStyles.headline.copyWith(
                color: palette.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (runs.isEmpty)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: NeuEmptyView(
                icon: CupertinoIcons.clock,
                message: 'Chưa có lịch sử chạy đồng bộ.',
              ),
            )
          else
            for (var i = 0; i < runs.length; i++) ...[
              if (i > 0) const AppDivider(),
              _AuditRunRow(run: runs[i]),
            ],
        ],
      ),
    );
  }
}

class _AuditRunRow extends StatelessWidget {
  const _AuditRunRow({required this.run});

  final SyncRun run;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final (label, tone) = _mapRunStatus(run.status);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  syncJobText(run.job),
                  style: AppTextStyles.bodyNumber.copyWith(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              StatusBadge(label: label, tone: tone),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${syncTriggerText(run.triggerType)} • ${MarketFormat.price(run.rowsAffected)} dòng • ${MarketFormat.dateTime(run.startedAt)}',
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
          if (run.fromDate != null || run.toDate != null)
            Text(
              'Khoảng: ${_formatDateString(run.fromDate)} → ${_formatDateString(run.toDate)}',
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
              ),
            ),
          if (run.errorMessage != null && run.errorMessage!.isNotEmpty)
            Text(
              run.errorMessage!,
              style: AppTextStyles.caption.copyWith(color: palette.danger),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}

class _CustomSyncSheet extends StatefulWidget {
  const _CustomSyncSheet({required this.onSubmit});

  final void Function({
    required List<String> jobs,
    String? from,
    String? to,
    List<String>? symbols,
    List<String>? indexes,
    required bool async,
  })
  onSubmit;

  @override
  State<_CustomSyncSheet> createState() => _CustomSyncSheetState();
}

class _CustomSyncSheetState extends State<_CustomSyncSheet> {
  final Set<String> _selectedJobs = {'DAILY_OHLC'};
  final _fromController = TextEditingController();
  final _toController = TextEditingController();
  final _symbolsController = TextEditingController();
  final _indexesController = TextEditingController();
  bool _async = true;

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _symbolsController.dispose();
    _indexesController.dispose();
    super.dispose();
  }

  List<String> _parseCsv(String raw) => raw
      .split(',')
      .map((e) => e.trim().toUpperCase())
      .where((e) => e.isNotEmpty)
      .toList();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Chọn dữ liệu',
          style: AppTextStyles.label.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final job in SyncJobType.values)
              NeuChip(
                label: job.label,
                selected: _selectedJobs.contains(job.code),
                onTap: () => setState(() {
                  if (!_selectedJobs.remove(job.code)) {
                    _selectedJobs.add(job.code);
                  }
                }),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _SheetTextField(
          label: 'Từ ngày (yyyy-MM-dd)',
          controller: _fromController,
          placeholder: '2026-01-01',
        ),
        const SizedBox(height: AppSpacing.md),
        _SheetTextField(
          label: 'Đến ngày (yyyy-MM-dd)',
          controller: _toController,
          placeholder: '2026-12-31',
        ),
        const SizedBox(height: AppSpacing.md),
        _SheetTextField(
          label: 'Mã CK (phân cách bởi dấu phẩy)',
          controller: _symbolsController,
          placeholder: 'VCB, FPT, HPG',
        ),
        const SizedBox(height: AppSpacing.md),
        _SheetTextField(
          label: 'Chỉ số (phân cách bởi dấu phẩy)',
          controller: _indexesController,
          placeholder: 'VNINDEX, VN30',
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: Text(
                'Chạy nền (async)',
                style: AppTextStyles.body.copyWith(color: palette.textPrimary),
              ),
            ),
            AppSwitch(
              value: _async,
              onChanged: (v) => setState(() => _async = v),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        NeuPressable(
          fill: palette.accent,
          width: double.infinity,
          height: AppSizes.buttonHeight,
          radius: AppRadius.pill,
          onPressed: () => widget.onSubmit(
            jobs: _selectedJobs.toList(),
            from: _fromController.text.trim(),
            to: _toController.text.trim(),
            symbols: _parseCsv(_symbolsController.text),
            indexes: _parseCsv(_indexesController.text),
            async: _async,
          ),
          child: Text(
            'Thực thi đồng bộ',
            style: AppTextStyles.headline.copyWith(
              fontSize: 15,
              color: palette.onAccent,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _SheetTextField extends StatelessWidget {
  const _SheetTextField({
    required this.label,
    required this.controller,
    required this.placeholder,
  });

  final String label;
  final TextEditingController controller;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.label.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        NeuInset(
          height: AppSizes.inputHeight,
          radius: AppRadius.md,
          depth: 3,
          child: CupertinoTextField(
            controller: controller,
            placeholder: placeholder,
            decoration: null,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            cursorColor: palette.accent,
            style: AppTextStyles.body.copyWith(color: palette.textPrimary),
            placeholderStyle: AppTextStyles.body.copyWith(
              color: palette.textSecondary.withValues(alpha: 0.7),
            ),
          ),
        ),
      ],
    );
  }
}

String _formatDateString(String? raw) {
  if (raw == null || raw.isEmpty) return '—';
  final parsed = DateTime.tryParse(raw);
  return parsed != null ? MarketFormat.date(parsed) : raw;
}

(String, StatusTone) _mapRunStatus(String status) {
  return switch (status.toUpperCase()) {
    'SUCCESS' ||
    'SUCCEEDED' ||
    'COMPLETED' ||
    'DONE' => (syncStatusText(status), StatusTone.success),
    'RUNNING' ||
    'IN_PROGRESS' ||
    'STARTED' => (syncStatusText(status), StatusTone.info),
    'STOPPED' ||
    'CANCELLED' ||
    'STOP_REQUESTED' ||
    'PARTIAL' => (syncStatusText(status), StatusTone.warning),
    'FAILED' || 'ERROR' => (syncStatusText(status), StatusTone.danger),
    _ => (syncStatusText(status), StatusTone.neutral),
  };
}
