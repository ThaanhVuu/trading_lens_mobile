import 'package:byte_trading_mobile/feature/plan/plan_prompt.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/hint/market_term.dart';
import 'package:byte_trading_mobile/core/widget/hint/term_hint.dart';
import 'package:byte_trading_mobile/core/widget/market/as_of_date_chip.dart';
import 'package:byte_trading_mobile/feature/forecast/forecast_repository.dart';
import 'package:byte_trading_mobile/feature/crypto/crypto_section.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';

import 'dart:async';

import 'package:byte_trading_mobile/core/widget/load_more_on_scroll.dart';
import 'package:byte_trading_mobile/core/widget/loading_overlay.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/input_field.dart';
import 'package:byte_trading_mobile/core/widget/market/price_flash_text.dart';
import 'package:byte_trading_mobile/core/widget/market/symbol_tile.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_bottom_sheet.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_segmented_groove.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/core/widget/status_badge.dart';
import 'package:byte_trading_mobile/feature/market/market_cubit.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);

    return AppScaffold(
      backgroundColor: palette.background,
      child: SafeArea(
        bottom: false,
        child: _LiveRefresh(
          onRefresh: context.read<MarketCubit>().refreshLive,
          child: BlocBuilder<MarketCubit, MarketState>(
            builder: (context, state) {
              final cubit = context.read<MarketCubit>();
              // Tiền số giao dịch cả ngày đêm, không theo giờ sàn Việt Nam.
              final isLive = state.tab == MarketTab.crypto
                  ? state.wsConnected
                  : state.isLive &&
                        !(state.tab == MarketTab.board && state.date != null);
              return LoadMoreOnScroll(
                onLoadMore:
                    state.tab == MarketTab.board &&
                        state.status == RequestStatus.success &&
                        state.boardHasMore
                    ? cubit.loadBoard
                    : null,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH,
                    AppSpacing.sm,
                    AppSpacing.screenH,
                    110,
                  ),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: HintTap(
                            terms: const [
                              MarketTerm.stock,
                              MarketTerm.exchange,
                              MarketTerm.volume,
                              MarketTerm.priceLimits,
                            ],
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: AppSizes.minTouch,
                              ),
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      l10n.marketTitle,
                                      style: AppTextStyles.title.copyWith(
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  const HintIcon(size: 18),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isLive
                                    ? palette.statusSuccess
                                    : palette.textSecondary,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              isLive
                                  ? l10n.marketLive
                                  : state.wsConnected
                                  ? l10n.marketClosed
                                  : l10n.marketDisconnected,
                              style: AppTextStyles.caption.copyWith(
                                color: isLive
                                    ? palette.statusSuccess
                                    : palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Ẩn chứ không bỏ: chữ đang gõ phải còn khớp với bộ lọc bảng giá.
                    Visibility(
                      visible: state.tab != MarketTab.crypto,
                      maintainState: true,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: InputField(
                          placeholder: l10n.marketSearchHint,
                          icon: CupertinoIcons.search,
                          onChanged: cubit.onSearchChanged,
                        ),
                      ),
                    ),
                    NeuSegmentedGroove<MarketTab>(
                      items: MarketTab.values,
                      selected: state.tab,
                      onChanged: cubit.setTab,
                      labelBuilder: (t) => switch (t) {
                        MarketTab.board => l10n.marketTabBoard,
                        MarketTab.indexesGroups => l10n.marketTabIndexes,
                        MarketTab.screener => l10n.marketTabScreener,
                        MarketTab.crypto => l10n.marketTabCrypto,
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (state.tab == MarketTab.board)
                      _BoardSection(state: state)
                    else if (state.tab == MarketTab.indexesGroups)
                      _IndexesGroupsSection(state: state)
                    else if (state.tab == MarketTab.screener)
                      _ScreenerSection(state: state)
                    else
                      CryptoSection(
                        repository: getIt<ForecastRepository>(),
                        wsHub: getIt<MarketWsHub>(),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Gọi [onRefresh] theo nhịp, chỉ khi màn này đang hiện ra.
class _LiveRefresh extends StatefulWidget {
  const _LiveRefresh({required this.onRefresh, required this.child});

  final VoidCallback onRefresh;
  final Widget child;

  @override
  State<_LiveRefresh> createState() => _LiveRefreshState();
}

class _LiveRefreshState extends State<_LiveRefresh> {
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    // Tab khác hoặc trang khác che lên thì khung bên dưới bị tắt ticker.
    _timer = TickerMode.valuesOf(context).enabled
        ? Timer.periodic(const Duration(seconds: 10), (_) => widget.onRefresh())
        : null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _IndexPrice extends StatelessWidget {
  const _IndexPrice({required this.index});

  final IndexSummary index;

  @override
  Widget build(BuildContext context) {
    final direction = MarketFormat.resolveDirection(changePct: index.changePct);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        PriceFlashText(price: index.close, direction: direction, isIndex: true),
        Text(
          MarketFormat.signedPct(index.changePct, withArrow: true),
          style: AppTextStyles.labelNumber.copyWith(
            color: MarketFormat.colorFor(context.market, direction),
          ),
        ),
      ],
    );
  }
}

class _BoardSection extends StatelessWidget {
  const _BoardSection({required this.state});

  final MarketState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final cubit = context.read<MarketCubit>();
    final l10n = AppLocalizations.of(context);
    final exchanges = <String?>[null, 'HOSE', 'HNX', 'UPCOM'];
    final sorts = [
      ('value', context.l10n.sortValue),
      ('volume', context.l10n.volumeLabel),
      ('changePct', context.l10n.sortChange),
      ('code', context.l10n.sortCode),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              AsOfDateChip(date: state.date, onChanged: cubit.setDate),
              const SizedBox(width: AppSpacing.sm),
              for (final ex in exchanges) ...[
                NeuChip(
                  label: ex ?? l10n.commonAll,
                  selected: state.exchange == ex,
                  onTap: () => cubit.setExchange(ex),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              for (final s in sorts) ...[
                NeuChip(
                  label: state.sort == s.$1
                      ? '${s.$2} ${state.order == 'desc' ? '↓' : '↑'}'
                      : s.$2,
                  selected: state.sort == s.$1,
                  onTap: () => cubit.setSort(s.$1),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.status == RequestStatus.loading && state.boardRows.isEmpty)
          const NeuSkeleton(height: 300)
        else if (state.status == RequestStatus.failure &&
            state.boardRows.isEmpty)
          ApiErrorView(
            errorKey: state.errorKey ?? 'unknown',
            onRetry: () => cubit.loadBoard(reset: true),
          )
        else if (state.boardRows.isEmpty &&
            state.searchQuery.isNotEmpty &&
            state.status == RequestStatus.success)
          NeuEmptyView(
            icon: CupertinoIcons.search,
            message: context.l10n.searchNotFound(state.searchQuery),
          )
        else ...[
          LoadingOverlay(
            loading: state.status == RequestStatus.loading,
            child: NeuSectionCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < state.boardRows.length; i++)
                    SymbolTile(
                      key: ValueKey(state.boardRows[i].code),
                      code: state.boardRows[i].code,
                      subtitle: state.boardRows[i].name,
                      exchange: state.boardRows[i].exchange,
                      price: state.boardRows[i].close,
                      reference: state.boardRows[i].reference,
                      changePct: state.boardRows[i].changePct,
                      volume: state.boardRows[i].volume,
                      showDivider: i > 0,
                      onTap: () => context.push(
                        Uri(
                          path: '/stocks/${state.boardRows[i].code}',
                          queryParameters: state.date == null
                              ? null
                              : {'date': apiDate(state.date)},
                        ).toString(),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (state.boardHasMore && state.status != RequestStatus.loading) ...[
            const SizedBox(height: AppSpacing.md),
            NeuPressable(
              height: AppSizes.buttonHeight,
              radius: AppRadius.pill,
              onPressed: state.loadingMore ? null : () => cubit.loadBoard(),
              child: state.loadingMore
                  ? CupertinoActivityIndicator(color: palette.accent)
                  : Text(
                      context.l10n.loadMore,
                      style: AppTextStyles.label.copyWith(
                        color: palette.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ],
        ],
      ],
    );
  }
}

class _IndexesGroupsSection extends StatelessWidget {
  const _IndexesGroupsSection({required this.state});

  final MarketState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);

    if (state.status == RequestStatus.loading && state.indexes.isEmpty) {
      return const NeuSkeleton(height: 260);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NeuSectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: SectionTitle(
                  '${l10n.marketIndexes} (${state.indexes.length})',
                  terms: const [MarketTerm.marketIndex, MarketTerm.exchange],
                ),
              ),
              for (final idx in state.indexes)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.push('/indexes/${idx.symbol}'),
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: AppSizes.symbolRowHeight,
                    ),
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                idx.symbol,
                                style: AppTextStyles.headline.copyWith(
                                  color: palette.textPrimary,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                idx.name,
                                style: AppTextStyles.caption.copyWith(
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (idx.close != null) ...[
                          _IndexPrice(index: idx),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                        Icon(
                          CupertinoIcons.chevron_right,
                          size: 16,
                          color: palette.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        NeuSectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  '${l10n.marketGroups} (${state.groups.length})',
                  style: AppTextStyles.headline.copyWith(
                    color: palette.textPrimary,
                    fontSize: 15,
                  ),
                ),
              ),
              for (final g in state.groups)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.push('/groups/${g.slug}'),
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: AppSizes.symbolRowHeight,
                    ),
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
                            g.label,
                            style: AppTextStyles.body.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        StatusBadge(
                          label: context.l10n.symbolCount(g.symbolCount),
                          tone: StatusTone.neutral,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ScreenerSection extends StatelessWidget {
  const _ScreenerSection({required this.state});

  final MarketState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final cubit = context.read<MarketCubit>();
    final l10n = AppLocalizations.of(context);
    final presets = [
      ('all', context.l10n.allLabel),
      ('oversold', 'RSI < 30'),
      ('overbought', 'RSI > 70'),
      ('breakout', context.l10n.presetBreakout),
      ('liquidity', context.l10n.presetLiquidity),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (final p in presets) ...[
                NeuChip(
                  label: p.$2,
                  selected: state.screenerPreset == p.$1,
                  onTap: () => cubit.applyScreenerPreset(p.$1),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              NeuChip(
                label: l10n.marketFilter,
                selected: state.screenerPreset == 'custom',
                onTap: () => _openFilterSheet(context, cubit, state.criteria),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.status == RequestStatus.loading && state.screenerRows.isEmpty)
          const NeuSkeleton(height: 260)
        else if (state.screenerRows.isEmpty)
          NeuEmptyView(
            icon: CupertinoIcons.slider_horizontal_3,
            message: context.l10n.screenerEmpty,
          )
        else
          LoadingOverlay(
            loading: state.status == RequestStatus.loading,
            child: NeuSectionCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < state.screenerRows.length; i++)
                    SymbolTile(
                      key: ValueKey(state.screenerRows[i].code),
                      code: state.screenerRows[i].code,
                      subtitle: state.screenerRows[i].name,
                      exchange: state.screenerRows[i].exchange,
                      price: state.screenerRows[i].close,
                      reference: state.screenerRows[i].reference,
                      changePct: state.screenerRows[i].changePct,
                      volume: state.screenerRows[i].volume,
                      extraBadge: state.screenerRows[i].rsi14 != null
                          ? StatusBadge(
                              label:
                                  'RSI ${MarketFormat.indexValue(state.screenerRows[i].rsi14).split(',').first}',
                              tone: (state.screenerRows[i].rsi14 ?? 50) <= 30
                                  ? StatusTone.success
                                  : (state.screenerRows[i].rsi14 ?? 50) >= 70
                                  ? StatusTone.danger
                                  : StatusTone.neutral,
                            )
                          : null,
                      showDivider: i > 0,
                      onTap: () =>
                          context.push('/stocks/${state.screenerRows[i].code}'),
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        const DisclaimerFooter(),
        if (state.screenerRows.isNotEmpty)
          Text(
            context.l10n.resultCount(state.screenerRows.length),
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
      ],
    );
  }

  void _openFilterSheet(
    BuildContext context,
    MarketCubit cubit,
    ScreenerCriteria current,
  ) {
    String? exchange = current.exchange;
    String minRsi = current.minRsi?.toString() ?? '';
    String maxRsi = current.maxRsi?.toString() ?? '';
    String minChange = current.minChangePct?.toString() ?? '';
    String minVol = current.minVolume?.toString() ?? '';

    showNeuBottomSheet<void>(
      context: context,
      title: context.l10n.screenerAdvanced,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final palette = ctx.palette;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (final ex in [null, 'HOSE', 'HNX', 'UPCOM']) ...[
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: NeuChip(
                          label: ex ?? context.l10n.allLabel,
                          selected: exchange == ex,
                          onTap: () => setState(() => exchange = ex),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              InputField(
                placeholder: context.l10n.screenerMinRsi,
                icon: CupertinoIcons.waveform_path,
                keyboardType: TextInputType.number,
                onChanged: (v) => minRsi = v,
              ),
              const SizedBox(height: AppSpacing.sm),
              InputField(
                placeholder: context.l10n.screenerMaxRsi,
                icon: CupertinoIcons.waveform_path,
                keyboardType: TextInputType.number,
                onChanged: (v) => maxRsi = v,
              ),
              const SizedBox(height: AppSpacing.sm),
              InputField(
                placeholder: context.l10n.screenerMinChange,
                icon: CupertinoIcons.arrow_up_right,
                keyboardType: TextInputType.number,
                onChanged: (v) => minChange = v,
              ),
              const SizedBox(height: AppSpacing.sm),
              InputField(
                placeholder: context.l10n.screenerMinVolume,
                icon: CupertinoIcons.chart_bar,
                keyboardType: TextInputType.number,
                onChanged: (v) => minVol = v,
              ),
              const SizedBox(height: AppSpacing.lg),
              NeuPressable(
                fill: palette.accent,
                height: AppSizes.buttonHeight,
                radius: AppRadius.pill,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  cubit.loadScreener(
                    ScreenerCriteria(
                      exchange: exchange,
                      minRsi: double.tryParse(minRsi),
                      maxRsi: double.tryParse(maxRsi),
                      minChangePct: double.tryParse(minChange),
                      minVolume: int.tryParse(minVol),
                    ),
                    preset: 'custom',
                  );
                },
                child: Text(
                  context.l10n.screenerApply,
                  style: AppTextStyles.headline.copyWith(
                    color: palette.onAccent,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
