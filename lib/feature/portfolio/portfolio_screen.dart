import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/hint/market_term.dart';
import 'package:byte_trading_mobile/core/widget/hint/term_hint.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/chart/equity_curve_chart.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/portfolio/portfolio_repository.dart';
import 'package:byte_trading_mobile/feature/portfolio/review_card.dart';
import 'package:byte_trading_mobile/feature/portfolio/trade_sheet.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({
    super.key,
    required this.repository,
    required this.signedIn,
    this.onHasTrades,
  });

  final PortfolioRepository repository;
  final bool signedIn;

  /// Gọi khi danh mục đã có giao dịch, để bài học mua thử được tính là xong.
  final VoidCallback? onHasTrades;

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  PortfolioData? _data;
  List<PortfolioPoint> _history = const [];
  String? _errorKey;

  @override
  void initState() {
    super.initState();
    if (widget.signedIn) _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        widget.repository.fetch(),
        widget.repository.fetchHistory(),
      ]);
      if (!mounted) return;
      setState(() {
        _data = results[0] as PortfolioData;
        _history = results[1] as List<PortfolioPoint>;
        _errorKey = null;
      });
      if (_data!.trades.isNotEmpty) widget.onHasTrades?.call();
    } on ApiException catch (e) {
      _fail(e.l10nKey);
    }
  }

  void _fail(String key) {
    if (mounted) setState(() => _errorKey = key);
  }

  Future<void> _add() async {
    if (await showTradeSheet(context, repository: widget.repository)) {
      await _load();
    }
  }

  Future<void> _delete(PortfolioTrade trade) async {
    final l10n = context.l10n;
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(l10n.portfolioDeleteAsk),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.repository.delete(trade.id);
      await _load();
    } on ApiException catch (e) {
      _fail(e.l10nKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: palette.background,
        middle: Text(l10n.portfolioTitle),
        trailing: widget.signedIn
            ? CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: _add,
                child: Icon(CupertinoIcons.add, color: palette.accent),
              )
            : null,
      ),
      child: SafeArea(
        child: widget.signedIn
            ? CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  CupertinoSliverRefreshControl(onRefresh: _load),
                  SliverPadding(
                    padding: const EdgeInsets.all(AppSpacing.screenH),
                    sliver: SliverList.list(children: _content(context)),
                  ),
                ],
              )
            : NeuEmptyView(
                icon: CupertinoIcons.briefcase,
                message: l10n.authGuestPrompt,
                actionLabel: l10n.loginTextButton,
                onAction: () => context.push(AppRouter.login),
              ),
      ),
    );
  }

  List<Widget> _content(BuildContext context) {
    final l10n = context.l10n;
    final data = _data;
    final error = _errorKey;
    return [
      if (error != null) ...[
        NeuErrorView(message: l10n.apiError(error), onRetry: _load),
        const SizedBox(height: AppSpacing.lg),
      ],
      if (data == null) ...[
        if (error == null) const NeuSkeleton(height: 220),
      ] else if (data.trades.isEmpty)
        NeuEmptyView(
          icon: CupertinoIcons.briefcase,
          message: l10n.portfolioEmpty,
          actionLabel: l10n.portfolioAdd,
          onAction: _add,
        )
      else ...[
        _Summary(data: data),
        if (_history.length > 1) ...[
          const SizedBox(height: AppSpacing.lg),
          _HistoryCard(points: _history),
        ],
        if (data.positions.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          _Section(
            title: l10n.portfolioPositions,
            children: [for (final p in data.positions) _PositionRow(p)],
          ),
          const SizedBox(height: AppSpacing.lg),
          // Giao dịch đổi thì nhận xét cũ hết đúng, nên dựng lại thẻ.
          ReviewCard(
            key: ValueKey(data.trades.map((t) => t.id).join()),
            repository: widget.repository,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        _Section(
          title: l10n.portfolioTrades,
          children: [
            for (final t in data.trades)
              _TradeRow(t, onDelete: () => _delete(t)),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.portfolioNote,
          style: AppTextStyles.caption.copyWith(
            color: context.palette.textSecondary,
          ),
        ),
      ],
    ];
  }
}

Color _pnlColor(BuildContext context, double value) => value > 0
    ? context.market.up
    : value < 0
    ? context.market.down
    : context.market.reference;

class _Summary extends StatelessWidget {
  const _Summary({required this.data});

  final PortfolioData data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final caption = AppTextStyles.caption.copyWith(
      color: palette.textSecondary,
    );
    Widget amount(String label, double value, [String suffix = '']) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: caption),
          Text(
            '${MarketFormat.signedInt(value)} đ$suffix',
            style: AppTextStyles.labelNumber.copyWith(
              color: _pnlColor(context, value),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            l10n.portfolioValue,
            terms: const [MarketTerm.practice, MarketTerm.risk],
          ),
          Text(
            MarketFormat.price(data.marketValue, withUnit: true),
            style: AppTextStyles.displayPrice.copyWith(
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              amount(
                l10n.portfolioPnl,
                data.pnl,
                data.cost > 0
                    ? ' (${MarketFormat.signedPct(data.pnl / data.cost * 100)})'
                    : '',
              ),
              amount(l10n.portfolioRealized, data.realized),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.points});

  final List<PortfolioPoint> points;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final index = [for (final p in points) ?p.benchmarkPnl];
    final comparable = index.length == points.length;
    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.portfolioChart,
            style: AppTextStyles.headline.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 140,
            child: EquityCurveChart(
              points: [for (final p in points) p.pnl],
              compare: comparable ? index : null,
              color: palette.accent,
              baseline: 0,
            ),
          ),
          if (comparable)
            Text(
              l10n.portfolioLegend('${MarketFormat.signedInt(index.last)} đ'),
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => NeuSectionCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(
            title,
            style: AppTextStyles.headline.copyWith(
              color: context.palette.textPrimary,
            ),
          ),
        ),
        for (final child in children)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: context.palette.outline)),
            ),
            child: child,
          ),
      ],
    ),
  );
}

class _PositionRow extends StatelessWidget {
  const _PositionRow(this.position);

  final Position position;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = _pnlColor(context, position.pnl);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push('/stocks/${position.symbol}'),
      child: Row(
        children: [
          Expanded(
            child: _TwoLines(
              position.symbol,
              context.l10n.portfolioHolding(
                MarketFormat.price(position.quantity),
                MarketFormat.price(position.averageCost),
              ),
              palette.textPrimary,
            ),
          ),
          _TwoLines(
            MarketFormat.price(position.price),
            '${MarketFormat.signedInt(position.pnl)} '
            '(${MarketFormat.signedPct(position.pnlPct)})',
            color,
            end: true,
          ),
        ],
      ),
    );
  }
}

class _TradeRow extends StatelessWidget {
  const _TradeRow(this.trade, {required this.onDelete});

  final PortfolioTrade trade;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _TwoLines(
            '${trade.buy ? l10n.portfolioBuy : l10n.portfolioSell} ${trade.symbol}',
            '${MarketFormat.price(trade.quantity)} × '
                '${MarketFormat.price(trade.price)} · '
                '${MarketFormat.isoDate(trade.tradeDate)}',
            context.palette.textPrimary,
          ),
        ),
        CupertinoButton(
          padding: const EdgeInsets.all(AppSpacing.xs),
          onPressed: onDelete,
          child: Icon(
            CupertinoIcons.trash,
            size: 16,
            color: context.palette.danger,
          ),
        ),
      ],
    );
  }
}

class _TwoLines extends StatelessWidget {
  const _TwoLines(this.top, this.bottom, this.color, {this.end = false});

  final String top;
  final String bottom;
  final Color color;
  final bool end;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: [
      Text(top, style: AppTextStyles.headline.copyWith(color: color)),
      Text(
        bottom,
        style: AppTextStyles.caption.copyWith(
          color: end ? color : context.palette.textSecondary,
        ),
      ),
    ],
  );
}
