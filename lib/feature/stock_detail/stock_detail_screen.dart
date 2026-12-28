import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/feature/personal/watch_star_button.dart';
import 'package:byte_trading_mobile/feature/plan/plan_cubit.dart';
import 'package:byte_trading_mobile/feature/plan/plan_prompt.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/hint/market_term.dart';
import 'package:byte_trading_mobile/core/widget/hint/term_hint.dart';
import 'package:byte_trading_mobile/core/widget/quick_actions.dart';
import 'package:byte_trading_mobile/core/widget/chip_scroller.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/util/timeframe_label.dart';
import 'package:byte_trading_mobile/core/widget/market/as_of_date_chip.dart';
import 'package:byte_trading_mobile/feature/forecast/forecast_repository.dart';
import 'package:byte_trading_mobile/feature/forecast/forecast_card.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/widget/loading_overlay.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/chart/candle_chart.dart';
import 'package:byte_trading_mobile/core/widget/market/change_chip.dart';
import 'package:byte_trading_mobile/core/widget/market/price_flash_text.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_segmented_groove.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/core/widget/status_badge.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_picker_sheet.dart';
import 'package:byte_trading_mobile/feature/stock_detail/financial_table.dart';
import 'package:byte_trading_mobile/feature/stock_detail/indicator_guide.dart';
import 'package:byte_trading_mobile/feature/stock_detail/stock_detail_cubit.dart';
import 'package:byte_trading_mobile/feature/stock_detail/stock_detail_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:byte_trading_mobile/feature/overview/related_news_card.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:byte_trading_mobile/feature/portfolio/portfolio_repository.dart';
import 'package:byte_trading_mobile/feature/portfolio/trade_sheet.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class StockDetailScreen extends StatelessWidget {
  const StockDetailScreen({super.key, required this.code});

  final String code;

  static const _timeframes = ['1m', '5m', '15m', '1h', '1D', '1W', '1M'];
  static const _overlayIndicators = ['SMA', 'EMA', 'BOLLINGER', 'VWAP'];
  static const _oscIndicators = [
    'RSI',
    'MACD',
    'STOCHASTIC',
    'ATR',
    'MOMENTUM',
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);

    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        backgroundColor: palette.background,
        border: null,
        middle: Text(code.toUpperCase()),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            WatchStarButton(code: code.toUpperCase()),
            if (context.isFrost) const SizedBox(width: AppSpacing.sm),
            NavIconButton(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              icon: CupertinoIcons.bell,
              label: l10n.alertCreate,
              onPressed: () => showCreateAlertSheet(
                context,
                initialSymbol: code.toUpperCase(),
              ),
            ),
          ],
        ),
      ),
      child: SafeArea(
        child: BlocBuilder<StockDetailCubit, StockDetailState>(
          builder: (context, state) {
            final cubit = context.read<StockDetailCubit>();
            if (state.status == RequestStatus.loading && state.detail == null) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.screenH),
                child: Column(
                  children: [
                    NeuSkeleton(height: 76),
                    SizedBox(height: AppSpacing.md),
                    NeuSkeleton(height: 280),
                  ],
                ),
              );
            }
            if (state.status == RequestStatus.failure && state.detail == null) {
              return ApiErrorView(
                errorKey: state.errorKey ?? 'unknown',
                onRetry: cubit.loadInitial,
              );
            }
            final detail = state.detail;
            if (detail == null) return const SizedBox.shrink();

            final price = state.livePrice ?? detail.close;
            final changePct = state.liveChangePct ?? detail.changePct;
            final session = detail.latestSession;
            // Giá trực tiếp sang phiên mới hơn thì số liệu phiên đã lưu là của hôm trước.
            final outdated =
                session != null &&
                (state.liveDate?.compareTo(session.tradingDate) ?? 0) > 0;
            final reference = outdated
                ? state.liveReference
                : session?.reference;
            final ceiling = outdated ? state.liveCeiling : session?.ceiling;
            final floor = outdated ? state.liveFloor : session?.floorPrice;
            final storedVolume = outdated ? null : session?.volume;
            final dir = MarketFormat.resolveDirection(
              close: price,
              reference: reference,
              ceiling: ceiling,
              floor: floor,
              changePct: changePct,
            );

            final chartBars = state.replayActive && state.replayData != null
                ? state.replayData!.frames
                      .take(state.replayIndex + 1)
                      .map((f) => f.bar)
                      .toList()
                : state.bars;

            final overlays = _buildOverlays(context, state, chartBars);
            final oscPane = _buildOscillator(context, state, chartBars);

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.sm,
                AppSpacing.screenH,
                AppSpacing.xl,
              ),
              children: [
                Text(
                  '${detail.name} · ${detail.exchange}',
                  style: AppTextStyles.label.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    PriceFlashText(
                      price: price,
                      volume: state.liveVolume ?? storedVolume,
                      direction: dir,
                      withUnit: true,
                      style: AppTextStyles.displayPrice,
                    ),
                    IntrinsicWidth(
                      child: ChangeChip(changePct: changePct, direction: dir),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                HintTap(
                  terms: const [MarketTerm.priceLimits, MarketTerm.volume],
                  child: Row(
                    children: [
                      for (final (label, value, color) in [
                        (
                          l10n.priceFloor,
                          MarketFormat.price(floor),
                          context.market.floor,
                        ),
                        (
                          l10n.priceReference,
                          MarketFormat.price(reference),
                          context.market.reference,
                        ),
                        (
                          l10n.priceCeiling,
                          MarketFormat.price(ceiling),
                          context.market.ceiling,
                        ),
                        (
                          l10n.totalVolume,
                          MarketFormat.compactVolume(
                            state.liveVolume ?? storedVolume,
                          ),
                          palette.textPrimary,
                        ),
                      ])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(
                              right: AppSpacing.sm,
                            ),
                            child: _MiniStat(label, value, color),
                          ),
                        ),
                      const HintIcon(),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                NeuSegmentedGroove<StockTab>(
                  items: StockTab.values,
                  selected: state.tab,
                  onChanged: cubit.setTab,
                  labelBuilder: (i) => switch (i) {
                    StockTab.chart => l10n.stockDetailChart,
                    StockTab.valuation => l10n.stockDetailValuation,
                    StockTab.statements => l10n.stockDetailStatements,
                    StockTab.events => l10n.stockDetailEvents,
                    StockTab.sessions => l10n.stockDetailSessions,
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                if (state.tab == StockTab.chart) ...[
                  QuickActions([
                    (
                      icon: CupertinoIcons.chat_bubble_2,
                      label: l10n.assistantTitle,
                      onTap: () =>
                          context.push(AppRouter.assistantFor(detail.code)),
                    ),
                    (
                      icon: CupertinoIcons.time,
                      label: l10n.simTitle,
                      onTap: () => context.push(
                        Uri(
                          path: '/stocks/${detail.code}/simulate',
                          queryParameters: state.chartTo == null
                              ? null
                              : {'date': apiDate(state.chartTo)},
                        ).toString(),
                      ),
                    ),
                    (
                      icon: CupertinoIcons.briefcase,
                      label: l10n.portfolioTitle,
                      onTap: () => showTradeSheet(
                        context,
                        repository: getIt<PortfolioRepository>(),
                        symbol: detail.code,
                      ),
                    ),
                    (
                      icon: CupertinoIcons.graph_square,
                      label: l10n.backtestShort,
                      onTap: () =>
                          context.push('/stocks/${detail.code}/backtest'),
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.lg),

                  // Chart Card
                  NeuSectionCard(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionTitle(
                          l10n.chartPrice,
                          terms: const [MarketTerm.candle],
                          trailing: AsOfDateChip(
                            date: state.chartTo,
                            onChanged: cubit.setChartDate,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        NeuSegmentedGroove<String>(
                          items: _timeframes,
                          selected: state.timeframe,
                          onChanged: cubit.selectTimeframe,
                          labelBuilder: (tf) => timeframeLabel(l10n, tf),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        LoadingOverlay(
                          loading:
                              state.chartLoading ||
                              state.activeIndicators.any(
                                (n) => !state.indicatorData.containsKey(n),
                              ),
                          child: CandleChart(
                            bars: chartBars,
                            // Giá tham chiếu hôm nay không thuộc đoạn quá khứ.
                            referencePrice: state.chartTo == null
                                ? reference
                                : null,
                            overlays: overlays,
                            oscillatorPane: oscPane,
                          ),
                        ),
                        if (state.replayActive && state.replayData != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Replay ${state.replayIndex + 1}/${state.replayData!.frames.length}',
                                  style: AppTextStyles.labelNumber.copyWith(
                                    color: palette.accent,
                                  ),
                                ),
                              ),
                              CupertinoButton(
                                padding: const EdgeInsets.all(AppSpacing.xs),
                                onPressed: cubit.replayReset,
                                child: Icon(
                                  CupertinoIcons.restart,
                                  size: 18,
                                  color: palette.textSecondary,
                                ),
                              ),
                              CupertinoButton(
                                padding: const EdgeInsets.all(AppSpacing.xs),
                                onPressed: cubit.replayPlayPause,
                                child: Icon(
                                  state.replayPlaying
                                      ? CupertinoIcons.pause_fill
                                      : CupertinoIcons.play_fill,
                                  size: 18,
                                  color: palette.accent,
                                ),
                              ),
                              CupertinoButton(
                                padding: const EdgeInsets.all(AppSpacing.xs),
                                onPressed: cubit.replayStepForward,
                                child: Icon(
                                  CupertinoIcons.forward_end_fill,
                                  size: 18,
                                  color: palette.accent,
                                ),
                              ),
                            ],
                          ),
                        ],
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => showIndicatorGuide(context),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: AppSizes.minTouch,
                            ),
                            child: Row(
                              children: [
                                Text(
                                  l10n.chartIndicators,
                                  style: AppTextStyles.label.copyWith(
                                    color: palette.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                const HintIcon(),
                                const Spacer(),
                                // Phát lại chỉ có cho đoạn mới nhất.
                                if (state.chartTo == null)
                                  CupertinoButton(
                                    padding: EdgeInsets.zero,
                                    onPressed: cubit.toggleReplay,
                                    child: Text(
                                      state.replayActive
                                          ? l10n.replayOff
                                          : '▶ ${l10n.stockDetailReplay}',
                                      style: AppTextStyles.label.copyWith(
                                        color: palette.accent,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        ChipScroller(
                          children: [
                            for (final name in [
                              ..._overlayIndicators,
                              ..._oscIndicators,
                            ])
                              NeuChip(
                                label: name,
                                height: 28,
                                selected: state.activeIndicators.contains(name),
                                onTap: () =>
                                    _toggleIndicator(context, cubit, name),
                              ),
                          ],
                        ),
                        if (state.failedIndicator != null)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xs),
                            child: Text(
                              context.l10n.indicatorFailed(
                                state.failedIndicator!,
                              ),
                              style: AppTextStyles.caption.copyWith(
                                color: palette.danger,
                              ),
                            ),
                          ),
                        const SizedBox(height: AppSpacing.xs),
                        const DisclaimerFooter(),
                      ],
                    ),
                  ),

                  if (detail.indicators?.signal != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    NeuSectionCard(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        AppSpacing.md,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SectionTitle(
                                  context.l10n.technicalSignal,
                                  terms: const [MarketTerm.signal],
                                ),
                                Text(
                                  'RSI14: ${MarketFormat.decimal(detail.indicators?.rsi14, 1)} · '
                                  'SMA20: ${MarketFormat.price(detail.indicators?.sma20)}',
                                  style: AppTextStyles.labelNumber.copyWith(
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatusBadge(
                            label: switch (detail.indicators!.signal!) {
                              'BULLISH' => context.l10n.signalBullish,
                              'BEARISH' => context.l10n.signalBearish,
                              'OVERBOUGHT' => context.l10n.signalOverbought,
                              'OVERSOLD' => context.l10n.signalOversold,
                              _ => context.l10n.signalNeutral,
                            },
                            tone: switch (detail.indicators!.signal!) {
                              'BULLISH' => StatusTone.success,
                              'BEARISH' => StatusTone.danger,
                              _ => StatusTone.neutral,
                            },
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: AppSpacing.lg),
                  ForecastCard(
                    key: ValueKey('forecast-${detail.code}'),
                    code: detail.code,
                    repository: getIt<ForecastRepository>(),
                  ),
                  RelatedNewsCard(
                    key: ValueKey('news-${detail.code}'),
                    code: detail.code,
                    repository: getIt<OverviewRepository>(),
                  ),
                ] else
                  LoadingOverlay(
                    loading: state.tabLoading,
                    child: switch (state.tab) {
                      StockTab.chart || StockTab.valuation => _ValuationTab(
                        valuation: detail.valuation,
                      ),
                      // Chưa có gì thì chỉ hiện vòng xoay, chưa vội báo trống.
                      StockTab.statements
                          when state.tabLoading && state.statements.isEmpty =>
                        const SizedBox(height: 120),
                      StockTab.events
                          when state.tabLoading && state.events.isEmpty =>
                        const SizedBox(height: 120),
                      StockTab.sessions
                          when state.tabLoading && state.sessions.isEmpty =>
                        const SizedBox(height: 120),
                      StockTab.statements => _StatementsTab(
                        period: state.statementPeriod,
                        rows: state.statements,
                        onPeriodChanged: cubit.setStatementPeriod,
                      ),
                      StockTab.events => _EventsTab(
                        events: state.events.isNotEmpty
                            ? state.events
                            : detail.recentEvents,
                        shares: state.shares,
                      ),
                      StockTab.sessions => _SessionsTab(
                        sessions: state.sessions,
                      ),
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<IndicatorOverlaySeries> _buildOverlays(
    BuildContext context,
    StockDetailState state,
    List<ChartBar> bars,
  ) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final palette = context.palette;
    final indColors = [
      palette.accent,
      isDark ? const Color(0xFFFF9F43) : const Color(0xFFD97706),
      isDark ? const Color(0xFF9AA6BC) : const Color(0xFF475569),
    ];

    final out = <IndicatorOverlaySeries>[];
    var colorIdx = 0;
    for (final name in _overlayIndicators) {
      final series = state.indicatorData[name];
      if (series == null) continue;
      final keys = name == 'BOLLINGER'
          ? const ['upper', 'middle', 'lower']
          : const ['value'];
      for (final key in keys) {
        out.add(
          IndicatorOverlaySeries(
            label: name,
            color: indColors[colorIdx % indColors.length],
            valuesByIndex: _alignToBars(series, bars, key),
          ),
        );
      }
      colorIdx++;
    }
    return out;
  }

  /// Ghép giá trị chỉ báo vào đúng nến theo thời gian (kể cả phút).
  Map<int, double> _alignToBars(
    IndicatorSeries series,
    List<ChartBar> bars,
    String key,
  ) {
    final byTime = {for (final pt in series.points) pt.time: pt.values[key]};
    return {for (var i = 0; i < bars.length; i++) i: ?byTime[bars[i].time]};
  }

  IndicatorPaneSeries? _buildOscillator(
    BuildContext context,
    StockDetailState state,
    List<ChartBar> bars,
  ) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    for (final name in _oscIndicators) {
      final series = state.indicatorData[name];
      if (series == null) continue;
      final key = switch (name) {
        'MACD' => 'macd',
        'STOCHASTIC' => 'k',
        _ => 'value',
      };
      return IndicatorPaneSeries(
        label: '$name (${series.period})',
        color: isDark ? const Color(0xFFFF9F43) : const Color(0xFFD97706),
        valuesByIndex: _alignToBars(series, bars, key),
        guideLevels: name == 'RSI'
            ? const [30, 70]
            : name == 'STOCHASTIC'
            ? const [20, 80]
            : const [],
      );
    }
    return null;
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.label, this.value, this.color);

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Bốn cột chia đều: chữ to quá thì thu lại, không xuống dòng.
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: context.palette.textSecondary,
          ),
        ),
      ),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          style: AppTextStyles.labelNumber.copyWith(color: color),
        ),
      ),
    ],
  );
}

class _ValuationTab extends StatelessWidget {
  const _ValuationTab({required this.valuation});

  final Valuation? valuation;

  @override
  Widget build(BuildContext context) {
    final v = valuation;
    if (v == null) {
      return NeuEmptyView(
        icon: CupertinoIcons.doc_chart,
        message: context.l10n.valuationNone,
      );
    }
    final items = [
      ('P/E (TTM)', MarketFormat.decimal(v.pe), MarketTerm.pe),
      ('P/B', MarketFormat.decimal(v.pb), MarketTerm.pb),
      (
        'ROE',
        v.roePct != null ? '${MarketFormat.decimal(v.roePct, 1)} %' : '—',
        MarketTerm.roe,
      ),
      ('EPS', MarketFormat.price(v.eps), MarketTerm.eps),
      ('BVPS', MarketFormat.price(v.bvps), MarketTerm.bvps),
      (
        context.l10n.marketCap,
        MarketFormat.compactVnd(v.marketCap),
        MarketTerm.marketCap,
      ),
    ];

    // Ô cao theo cỡ chữ của máy, không thì chữ to bị tràn.
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    return NeuSectionCard(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: scale > 1.2 ? 2 : 3,
          mainAxisSpacing: AppSpacing.sm,
          crossAxisSpacing: AppSpacing.sm,
          mainAxisExtent: 20 + 34 * scale,
        ),
        itemCount: items.length,
        itemBuilder: (context, i) => HintTap(
          terms: [items[i].$3],
          child: NeuInset(
            depth: 2,
            radius: AppRadius.sm,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        items[i].$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: context.palette.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    const HintIcon(size: 12),
                  ],
                ),
                Text(
                  items[i].$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelNumber.copyWith(
                    color: context.palette.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatementsTab extends StatelessWidget {
  const _StatementsTab({
    required this.period,
    required this.rows,
    required this.onPeriodChanged,
  });

  final String period;
  final List<StatementRow> rows;
  final ValueChanged<String> onPeriodChanged;

  @override
  Widget build(BuildContext context) {
    return NeuSectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: NeuSegmentedGroove<String>(
              items: const ['QUARTER', 'ANNUAL'],
              selected: period,
              onChanged: onPeriodChanged,
              labelBuilder: (p) =>
                  p == 'QUARTER' ? context.l10n.byQuarter : context.l10n.byYear,
            ),
          ),
          if (rows.isEmpty)
            Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Text(context.l10n.statementsNone),
            )
          else
            FinancialTable(rows: rows, quarterly: period == 'QUARTER'),
        ],
      ),
    );
  }
}

class _EventsTab extends StatelessWidget {
  const _EventsTab({required this.events, required this.shares});

  final List<Disclosure> events;
  final List<ShareCount> shares;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        NeuSectionCard(
          padding: EdgeInsets.zero,
          child: events.isEmpty
              ? Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Text(context.l10n.eventsNone),
                )
              : Column(
                  children: [
                    for (var i = 0; i < events.length; i++)
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          border: i > 0
                              ? context.rowDivider(inset: AppSpacing.md)
                              : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                StatusBadge(
                                  label: events[i].eventType,
                                  tone: StatusTone.info,
                                ),
                                const Spacer(),
                                Text(
                                  MarketFormat.isoDate(
                                    events[i].effective ?? events[i].disclosed,
                                  ),
                                  style: AppTextStyles.caption.copyWith(
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              events[i].description,
                              style: AppTextStyles.label.copyWith(
                                color: palette.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        if (shares.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          NeuSectionCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(
                    context.l10n.sharesHistory,
                    style: AppTextStyles.headline.copyWith(
                      color: palette.textPrimary,
                      fontSize: 15,
                    ),
                  ),
                ),
                for (final s in shares.take(10))
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      border: context.rowDivider(inset: AppSpacing.md),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          MarketFormat.isoDate(s.reportDate),
                          style: AppTextStyles.labelNumber.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                        Text(
                          MarketFormat.compactVolume(s.outstanding),
                          style: AppTextStyles.labelNumber.copyWith(
                            color: palette.textPrimary,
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

class _SessionsTab extends StatelessWidget {
  const _SessionsTab({required this.sessions});

  final List<StockSession> sessions;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final market = context.market;
    if (sessions.isEmpty) {
      return NeuEmptyView(
        icon: CupertinoIcons.calendar,
        message: context.l10n.sessionsNone,
      );
    }
    return NeuSectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < sessions.take(20).length; i++)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                border: i > 0 ? context.rowDivider(inset: AppSpacing.md) : null,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      MarketFormat.isoDate(sessions[i].tradingDate),
                      style: AppTextStyles.labelNumber.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    MarketFormat.price(sessions[i].close),
                    style: AppTextStyles.labelNumber.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    context.l10n.foreignShares(
                      MarketFormat.compactVolume(
                        (sessions[i].foreignBuy ?? 0) -
                            (sessions[i].foreignSell ?? 0),
                      ),
                    ),
                    style: AppTextStyles.caption.copyWith(
                      color:
                          ((sessions[i].foreignBuy ?? 0) -
                                  (sessions[i].foreignSell ?? 0)) >=
                              0
                          ? market.up
                          : market.down,
                      fontFeatures: const [FontFeature.tabularFigures()],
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

/// Gói giới hạn số chỉ báo bật cùng lúc. Đổi qua lại giữa các chỉ báo khung phụ
/// không tính là bật thêm.
void _toggleIndicator(
  BuildContext context,
  StockDetailCubit cubit,
  String name,
) {
  final active = cubit.state.activeIndicators;
  final limit = PlanCubit.instance?.state.limits?.indicators;
  final oscillator = StockDetailCubit.oscillators.contains(name);
  final kept = active.where(
    (n) => !oscillator || !StockDetailCubit.oscillators.contains(n),
  );
  if (!active.contains(name) && limit != null && kept.length >= limit) {
    showApiErrorDialog(
      context,
      title: context.l10n.planLimitTitle,
      errorKey: 'market_plan_indicator_limit',
    );
    return;
  }
  cubit.toggleIndicator(name);
}
