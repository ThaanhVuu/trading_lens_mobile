import 'package:byte_trading_mobile/core/widget/confirm_delete.dart';
import 'package:byte_trading_mobile/feature/plan/plan_prompt.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/widget/market/symbol_search_field.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/input_field.dart';
import 'package:byte_trading_mobile/core/widget/market/symbol_tile.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_alert_dialog.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_bottom_sheet.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_segmented_groove.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/core/widget/status_badge.dart';
import 'package:byte_trading_mobile/feature/personal/alert_text.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_alert_cubit.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_alert_repository.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_picker_sheet.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:byte_trading_mobile/core/widget/tab_title.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class WatchlistAlertScreen extends StatelessWidget {
  const WatchlistAlertScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      // Tab này sống suốt vòng đời app nên phải tự tải lại khi đăng nhập/đăng xuất.
      BlocListener<AuthSessionCubit, AuthSessionState>(
        listenWhen: (prev, curr) => prev.user?.id != curr.user?.id,
        listener: (context, state) {
          final cubit = context.read<WatchlistAlertCubit>()..reset();
          if (state.isAuthenticated) cubit.loadAll();
        },
        child: _ReloadOnVisible(child: Builder(builder: _buildPage)),
      );

  Widget _buildPage(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final isAuthed = context.watch<AuthSessionCubit>().state.isAuthenticated;

    if (!isAuthed) {
      return AppScaffold(
        backgroundColor: palette.background,
        child: SafeArea(
          child: NeuEmptyView(
            icon: CupertinoIcons.star,
            message: l10n.authGuestPrompt,
            actionLabel: l10n.loginTextButton,
            onAction: () => context.push(AppRouter.login),
          ),
        ),
      );
    }

    return AppScaffold(
      backgroundColor: palette.background,
      child: SafeArea(
        bottom: false,
        child: BlocConsumer<WatchlistAlertCubit, WatchlistAlertState>(
          listenWhen: (prev, curr) =>
              prev.errorKey != curr.errorKey || prev.message != curr.message,
          listener: (context, state) {
            if (state.errorKey != null) {
              context.read<WatchlistAlertCubit>().clearNotice();
              showApiErrorDialog(
                context,
                title: l10n.watchlistTitle,
                errorKey: state.errorKey!,
              );
            } else if (state.message != null) {
              showCupertinoDialog<void>(
                context: context,
                builder: (ctx) => NeuAlertDialog(
                  title: l10n.watchlistAlerts,
                  message: state.message!,
                  buttonText: l10n.commonOk,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.read<WatchlistAlertCubit>().clearNotice();
                  },
                ),
              );
            }
          },
          builder: (context, state) {
            final cubit = context.read<WatchlistAlertCubit>();
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.sm,
                AppSpacing.screenH,
                110,
              ),
              children: [
                TabTitle(l10n.watchlistTitle),
                const SizedBox(height: AppSpacing.sm),
                NeuSegmentedGroove<int>(
                  items: const [0, 1],
                  selected: state.tab,
                  onChanged: cubit.setTab,
                  labelBuilder: (i) =>
                      i == 0 ? l10n.watchlistLists : l10n.watchlistAlerts,
                ),
                const SizedBox(height: AppSpacing.md),
                if (state.status == RequestStatus.loading &&
                    state.watchlists.isEmpty &&
                    state.alerts.isEmpty)
                  const NeuSkeleton(height: 220)
                else if (state.tab == 0)
                  _WatchlistsTab(state: state)
                else
                  _AlertsTab(state: state),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Shell tắt `TickerMode` của tab ẩn; dựa vào đó tải lại khi người dùng quay lại,
/// vì mã và cảnh báo có thể vừa được thêm từ màn chi tiết cổ phiếu.
class _ReloadOnVisible extends StatefulWidget {
  const _ReloadOnVisible({required this.child});

  final Widget child;

  @override
  State<_ReloadOnVisible> createState() => _ReloadOnVisibleState();
}

class _ReloadOnVisibleState extends State<_ReloadOnVisible> {
  bool? _visible;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (_visible == false &&
        visible &&
        context.read<AuthSessionCubit>().state.isAuthenticated) {
      context.read<WatchlistAlertCubit>().loadAll();
    }
    _visible = visible;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _WatchlistsTab extends StatefulWidget {
  const _WatchlistsTab({required this.state});

  final WatchlistAlertState state;

  @override
  State<_WatchlistsTab> createState() => _WatchlistsTabState();
}

class _WatchlistsTabState extends State<_WatchlistsTab> {
  final _symbol = TextEditingController();

  @override
  void dispose() {
    _symbol.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<WatchlistAlertCubit>();
    final active = widget.state.activeWatchlist;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (active != null) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              children: [
                for (final w in widget.state.watchlists) ...[
                  NeuChip(
                    label: '${w.name} (${w.symbolCount})',
                    selected: w.id == active.id,
                    onTap: () => cubit.selectWatchlist(w.id),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                NeuChip(
                  label: '+ ${l10n.commonCreate}',
                  selected: false,
                  onTap: () => _openCreateListSheet(context, cubit),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (active == null)
          NeuEmptyView(
            icon: CupertinoIcons.star,
            message: context.l10n.watchlistNone,
            actionLabel: l10n.watchlistCreate,
            onAction: () => _openCreateListSheet(context, cubit),
          )
        else ...[
          SymbolSearchField(
            controller: _symbol,
            search: getIt<MarketRepository>().searchSymbols,
            placeholder: context.l10n.watchlistAddHint,
            icon: CupertinoIcons.add,
            onSelected: cubit.addSymbol,
          ),
          const SizedBox(height: AppSpacing.md),
          if (active.items.isEmpty)
            NeuEmptyView(
              icon: CupertinoIcons.tray,
              message: context.l10n.watchlistEmptyList(active.name),
            )
          else
            NeuSectionCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < active.items.length; i++)
                    Row(
                      children: [
                        Expanded(
                          child: SymbolTile(
                            code: active.items[i].code,
                            subtitle: active.items[i].name,
                            exchange: active.items[i].exchange,
                            price: active.items[i].close,
                            changePct: active.items[i].changePct,
                            volume: active.items[i].volume,
                            showDivider: i > 0,
                            onTap: () =>
                                context.push('/stocks/${active.items[i].code}'),
                          ),
                        ),
                        CupertinoButton(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          onPressed: () async {
                            final code = active.items[i].code;
                            if (await confirmDelete(
                              context,
                              title: l10n.watchlistRemoveAsk(code, active.name),
                              action: l10n.watchlistRemove,
                            )) {
                              await cubit.removeSymbol(code);
                            }
                          },
                          child: Icon(
                            CupertinoIcons.trash,
                            size: 16,
                            color: palette.danger,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CupertinoButton(
                onPressed: () => _openNameSheet(
                  context,
                  title: l10n.watchlistRename,
                  action: l10n.watchlistRename,
                  initial: active.name,
                  onSubmit: (name) => cubit.renameWatchlist(active.id, name),
                ),
                child: Text(
                  l10n.watchlistRename,
                  style: AppTextStyles.caption.copyWith(color: palette.accent),
                ),
              ),
              Flexible(
                child: CupertinoButton(
                  onPressed: () async {
                    if (await confirmDelete(
                      context,
                      title: l10n.watchlistDeleteTitle,
                      message: l10n.watchlistDeleteAsk(
                        active.name,
                        active.symbolCount,
                      ),
                    )) {
                      await cubit.deleteWatchlist(active.id);
                    }
                  },
                  child: Text(
                    context.l10n.watchlistDelete(active.name),
                    style: AppTextStyles.caption.copyWith(
                      color: palette.danger,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  void _openCreateListSheet(BuildContext context, WatchlistAlertCubit cubit) {
    final l10n = AppLocalizations.of(context);
    _openNameSheet(
      context,
      title: l10n.watchlistCreate,
      action: l10n.commonCreate,
      onSubmit: cubit.createWatchlist,
    );
  }

  void _openNameSheet(
    BuildContext context, {
    required String title,
    required String action,
    required ValueChanged<String> onSubmit,
    String initial = '',
  }) {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController(text: initial);
    showNeuBottomSheet<void>(
      context: context,
      title: title,
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InputField(
            controller: name,
            placeholder: l10n.watchlistNameHint,
            icon: CupertinoIcons.star,
          ),
          const SizedBox(height: AppSpacing.md),
          NeuPressable(
            fill: ctx.palette.accent,
            height: AppSizes.buttonHeight,
            radius: AppRadius.pill,
            onPressed: () {
              if (name.text.trim().isNotEmpty) {
                onSubmit(name.text.trim());
                Navigator.of(ctx).pop();
              }
            },
            child: Text(
              action,
              style: AppTextStyles.headline.copyWith(
                color: ctx.palette.onAccent,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertsTab extends StatelessWidget {
  const _AlertsTab({required this.state});

  final WatchlistAlertState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<WatchlistAlertCubit>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: NeuPressable(
                fill: palette.accent,
                height: AppSizes.buttonHeight,
                radius: AppRadius.pill,
                onPressed: () =>
                    showCreateAlertSheet(context, onSubmit: cubit.createAlert),
                child: Text(
                  '+ ${l10n.alertCreate}',
                  style: AppTextStyles.label.copyWith(
                    color: palette.onAccent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: NeuPressable(
                height: AppSizes.buttonHeight,
                radius: AppRadius.pill,
                onPressed: cubit.evaluateNow,
                child: Text(
                  l10n.alertEvaluate,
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
        NeuPressable(
          height: AppSizes.buttonHeight,
          radius: AppRadius.pill,
          onPressed: cubit.linkTelegram,
          child: Text(
            l10n.alertTelegram,
            style: AppTextStyles.label.copyWith(
              color: palette.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (state.alerts.isEmpty)
          NeuEmptyView(
            icon: CupertinoIcons.bell,
            message: context.l10n.alertsNone,
          )
        else
          NeuSectionCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < state.alerts.length; i++)
                  _AlertRow(
                    alert: state.alerts[i],
                    showDivider: i > 0,
                    onToggle: () => cubit.toggleAlertStatus(state.alerts[i]),
                    onDelete: () async {
                      if (await confirmDelete(
                        context,
                        title: l10n.alertDeleteAsk(state.alerts[i].symbol),
                      )) {
                        await cubit.deleteAlert(state.alerts[i].id);
                      }
                    },
                  ),
              ],
            ),
          ),
        if (state.events.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          NeuSectionCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(
                    l10n.alertHistory,
                    style: AppTextStyles.headline.copyWith(
                      color: palette.textPrimary,
                      fontSize: 15,
                    ),
                  ),
                ),
                for (final ev in state.events.take(20))
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: palette.outline)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${ev.symbol} · ${[AlertCondition(ev.metric, ev.operator, ev.threshold, ev.observedValue), ...ev.extra].map((c) => alertConditionText(l10n, c)).join(' + ')}',
                            style: AppTextStyles.labelNumber.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          MarketFormat.dateTime(ev.triggeredAt),
                          style: AppTextStyles.caption.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({
    required this.alert,
    required this.showDivider,
    required this.onToggle,
    required this.onDelete,
  });

  final PriceAlert alert;
  final bool showDivider;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tone = switch (alert.status) {
      'ACTIVE' => StatusTone.success,
      'TRIGGERED' => StatusTone.warning,
      _ => StatusTone.neutral,
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(top: BorderSide(color: palette.outline))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      alert.symbol,
                      style: AppTextStyles.headline.copyWith(
                        color: palette.textPrimary,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    StatusBadge(
                      label: switch (alert.status) {
                        'ACTIVE' => context.l10n.alertStatusActive,
                        'PAUSED' => context.l10n.alertStatusPaused,
                        'TRIGGERED' => context.l10n.alertStatusTriggered,
                        _ => alert.status,
                      },
                      tone: tone,
                    ),
                  ],
                ),
                Text(
                  '${[AlertCondition(alert.metric, alert.operator, alert.threshold), ...alert.extra].map((c) => alertConditionText(context.l10n, c)).join(' + ')}'
                  '${alert.repeatHours == null ? '' : ' · ${context.l10n.alertRepeatsEvery(alert.repeatHours!)}'}'
                  '${alert.note != null && alert.note!.isNotEmpty ? ' · ${alert.note}' : ''}',
                  style: AppTextStyles.caption.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          CupertinoButton(
            padding: const EdgeInsets.all(AppSpacing.xs),
            onPressed: onToggle,
            child: Icon(
              alert.status == 'ACTIVE'
                  ? CupertinoIcons.pause_circle
                  : CupertinoIcons.play_circle,
              color: palette.accent,
              size: 20,
            ),
          ),
          CupertinoButton(
            padding: const EdgeInsets.all(AppSpacing.xs),
            onPressed: onDelete,
            child: Icon(CupertinoIcons.trash, color: palette.danger, size: 18),
          ),
        ],
      ),
    );
  }
}
