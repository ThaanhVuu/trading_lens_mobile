import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/widget/market/change_chip.dart';
import 'package:byte_trading_mobile/feature/plan/plan_prompt.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_segmented_groove.dart';
import 'package:byte_trading_mobile/core/widget/hint/market_term.dart';
import 'package:byte_trading_mobile/core/widget/hint/term_hint.dart';
import 'package:byte_trading_mobile/core/widget/chip_scroller.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/chart/equity_curve_chart.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/ranking/ranking_cubit.dart';
import 'package:byte_trading_mobile/feature/ranking/ranking_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class RankingScreen extends StatelessWidget {
  const RankingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(middle: Text(l10n.rankingTitle)),
      child: SafeArea(
        child: BlocBuilder<RankingCubit, RankingState>(
          builder: (context, state) {
            final cubit = context.read<RankingCubit>();
            final model = state.selected;
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.screenH),
              children: [
                ChipScroller(
                  clip: false,
                  children: [
                    for (final m in state.models)
                      NeuChip(
                        label: m.name,
                        selected: m.id == state.selectedId,
                        onTap: () => cubit.select(m.id),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _Note(text: l10n.rankingDisclaimer, color: palette.statusInfo),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () =>
                      context.push('/forecast-accuracy?market=stock'),
                  child: Text(
                    '${l10n.accuracyTitle} ▸',
                    style: AppTextStyles.label.copyWith(color: palette.accent),
                  ),
                ),
                if (state.picks?.bearish ?? false) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _Note(
                    text: l10n.rankingBearish,
                    color: palette.statusWarning,
                  ),
                ],
                if (model != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  _ModelCard(model: model, curve: state.curve),
                  if (state.signedIn) ...[
                    CupertinoButton(
                      onPressed: cubit.toggleSubscription,
                      child: Text(
                        state.subscriptions.contains(model.id)
                            ? l10n.rankingSubscribed
                            : l10n.rankingSubscribe,
                      ),
                    ),
                  ] else
                    const SizedBox(height: AppSpacing.md),
                  NeuSegmentedGroove<RankingTab>(
                    items: RankingTab.values,
                    selected: state.tab,
                    onChanged: cubit.setTab,
                    labelBuilder: (tab) => switch (tab) {
                      RankingTab.picks => l10n.rankingPicksTab,
                      RankingTab.journal => l10n.rankingJournalTab,
                      RankingTab.watchlist => l10n.rankingWatchlistTab,
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (state.status == RequestStatus.loading)
                  const NeuSkeleton(height: 180)
                else if (state.status == RequestStatus.failure)
                  ApiErrorView(
                    errorKey: state.errorKey ?? 'unknown',
                    onRetry: () => cubit.load(signedIn: state.signedIn),
                  )
                else if (model == null)
                  NeuEmptyView(
                    icon: CupertinoIcons.chart_bar,
                    message: l10n.rankingEmpty,
                  )
                else
                  ..._tabContent(context, state),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _tabContent(BuildContext context, RankingState state) {
    final l10n = AppLocalizations.of(context);
    switch (state.tab) {
      case RankingTab.picks:
        final picks = state.picks;
        if (picks == null) return const [];
        return [
          _Caption(
            text: l10n.rankingSession(MarketFormat.isoDate(picks.tradingDate)),
          ),
          _PickList(picks.picks),
        ];
      case RankingTab.journal:
        final journal = state.journal;
        if (journal == null) return const [];
        return [
          _Caption(
            text: journal.settled == 0
                ? l10n.rankingJournalPending
                : l10n.rankingJournalSummary(
                    '${journal.settled}',
                    MarketFormat.decimal(journal.avgReturnPct),
                    MarketFormat.decimal(journal.avgIndexPct),
                  ),
          ),
          for (final entry in journal.entries) _JournalRow(entry: entry),
        ];
      case RankingTab.watchlist:
        if (!state.signedIn) return [_Caption(text: l10n.rankingSignIn)];
        if (state.watchlist.isEmpty) {
          return [_Caption(text: l10n.rankingWatchlistEmpty)];
        }
        return [_PickList(state.watchlist)];
    }
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Text(
      text,
      style: AppTextStyles.caption.copyWith(
        color: context.palette.textSecondary,
      ),
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: AppRadius.smAll,
    ),
    child: Text(
      text,
      style: AppTextStyles.caption.copyWith(color: context.palette.textPrimary),
    ),
  );
}

class _ModelCard extends StatefulWidget {
  const _ModelCard({required this.model, required this.curve});

  final RankingModel model;
  final List<CurvePoint> curve;

  @override
  State<_ModelCard> createState() => _ModelCardState();
}

class _ModelCardState extends State<_ModelCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    final curve = widget.curve;
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    String pct(double v) =>
        '${(v * 100).toStringAsFixed(0)}%'.replaceFirst('-', '−');
    Widget row(String title, ModelMetrics? m) => m == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.label.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    for (final (label, value) in [
                      (l10n.rankingReturn, pct(m.cagr)),
                      (l10n.rankingSharpe, MarketFormat.decimal(m.sharpe)),
                      (l10n.rankingDrawdown, pct(m.maxDrawdown)),
                    ])
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label,
                              style: AppTextStyles.caption.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                            Text(
                              value,
                              style: AppTextStyles.bodyNumber.copyWith(
                                color: palette.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
    return NeuSectionCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            model.primary
                ? '${model.name} · ${l10n.rankingPrimary}'
                : model.name,
            terms: const [MarketTerm.ranking, MarketTerm.performance],
          ),
          Text(
            model.description,
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
          Semantics(
            button: true,
            expanded: _open,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _open = !_open),
              child: SizedBox(
                height: AppSizes.minTouch,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.rankingAbout,
                        style: AppTextStyles.label.copyWith(
                          color: palette.accent,
                        ),
                      ),
                    ),
                    Icon(
                      _open
                          ? CupertinoIcons.chevron_up
                          : CupertinoIcons.chevron_down,
                      size: 16,
                      color: palette.accent,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_open) row(l10n.rankingTest2026, model.test2026),
          if (_open) row(l10n.rankingBacktest, model.backtest),
          if (_open && curve.length > 1) ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 120,
              child: EquityCurveChart(
                points: [for (final p in curve) p.equity],
                compare: [for (final p in curve) p.index],
                color: palette.accent,
                baseline: 1,
              ),
            ),
            _Caption(text: l10n.rankingChartLegend),
          ],
        ],
      ),
    );
  }
}

/// Hàng phẳng trong một thẻ, không mỗi mã một thẻ (DESIGN.md mục 4).
class _PickList extends StatelessWidget {
  const _PickList(this.picks);

  final List<RankingPick> picks;

  @override
  Widget build(BuildContext context) => NeuSectionCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        for (final (i, pick) in picks.indexed)
          DecoratedBox(
            decoration: BoxDecoration(
              border: i > 0 ? context.rowDivider(inset: AppSpacing.md) : null,
            ),
            child: _PickRow(pick: pick),
          ),
      ],
    ),
  );
}

class _PickRow extends StatelessWidget {
  const _PickRow({required this.pick});

  final RankingPick pick;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final market = context.market;
    final l10n = AppLocalizations.of(context);
    final rank = pick.rank;
    final direction = MarketFormat.resolveDirection(changePct: pick.changePct);
    final position = rank == null
        ? l10n.rankingNotScored
        : pick.total == null
        ? '#$rank'
        : l10n.rankingPosition('$rank', '${pick.total}');
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push('/stocks/${pick.code}'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  position,
                  style: AppTextStyles.labelNumber.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  pick.code,
                  style: AppTextStyles.headline.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    MarketFormat.companyName(pick.name ?? ''),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ),
                if (pick.price != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    MarketFormat.price(pick.price),
                    style: AppTextStyles.bodyNumber.copyWith(
                      color: MarketFormat.colorFor(market, direction),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IntrinsicWidth(
                    child: ChangeChip(
                      changePct: pick.changePct,
                      direction: direction,
                      height: 20,
                    ),
                  ),
                ],
              ],
            ),
            if (pick.reasons.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final reason in pick.reasons)
                    Text(
                      '${reason.up ? '▲' : '▼'} ${reason.factor}',
                      style: AppTextStyles.caption.copyWith(
                        color: reason.up ? market.up : market.down,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _JournalRow extends StatelessWidget {
  const _JournalRow({required this.entry});

  final JournalEntry entry;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final market = context.market;
    final result = entry.returnPct;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${entry.signalDate}  ${entry.code}',
              style: AppTextStyles.bodyNumber.copyWith(
                color: palette.textPrimary,
              ),
            ),
          ),
          Text(
            result == null
                ? AppLocalizations.of(context).rankingPending
                : '${result >= 0 ? '+' : ''}${MarketFormat.decimal(result)}%',
            style: AppTextStyles.bodyNumber.copyWith(
              color: result == null
                  ? palette.textSecondary
                  : result >= 0
                  ? market.up
                  : market.down,
            ),
          ),
        ],
      ),
    );
  }
}
