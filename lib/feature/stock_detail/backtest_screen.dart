import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/util/thousands_formatter.dart';
import 'package:byte_trading_mobile/core/widget/chart/equity_curve_chart.dart';
import 'package:byte_trading_mobile/core/widget/input_field.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/stock_detail/stock_detail_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class BacktestScreen extends StatefulWidget {
  const BacktestScreen({super.key, required this.code});

  final String code;

  @override
  State<BacktestScreen> createState() => _BacktestScreenState();
}

class _BacktestScreenState extends State<BacktestScreen> {
  final _repo = getIt<StockDetailRepository>();
  String _strategy = 'SMA_CROSS';
  String _timeframe = '1D';
  final _capital = TextEditingController(text: '100.000.000');
  String _fast = '10';
  String _slow = '30';
  final String _fee = '0.15';
  bool _loading = false;
  String? _error;
  BacktestResult? _result;

  @override
  void dispose() {
    _capital.dispose();
    super.dispose();
  }

  String get _rule => switch (_strategy) {
    'RSI_MEAN_REVERSION' => context.l10n.btRsiRule,
    _ =>
      context.l10n.btCrossRule(
            _fast.isEmpty ? '10' : _fast,
            _slow.isEmpty ? '30' : _slow,
          ) +
          (_strategy == 'EMA_CROSS' ? context.l10n.btEmaNote : ''),
  };

  Future<void> _run() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _repo.runBacktest(
        code: widget.code,
        strategy: _strategy,
        timeframe: _timeframe,
        initialCapital: ThousandsFormatter.parse(_capital.text) ?? 100000000,
        fastPeriod: int.tryParse(_fast) ?? 10,
        slowPeriod: int.tryParse(_slow) ?? 30,
        feePct: double.tryParse(_fee) ?? 0.15,
      );
      if (!mounted) return;
      setState(() {
        _result = res;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.l10nKey : 'unknown';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final market = context.market;
    final l10n = AppLocalizations.of(context);

    return CupertinoPageScaffold(
      backgroundColor: palette.background,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: palette.background,
        border: null,
        middle: Text('${l10n.stockDetailBacktest} · ${widget.code}'),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          children: [
            NeuSectionCard(
              child: Text(
                context.l10n.btIntro,
                style: AppTextStyles.label.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            NeuSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      children: [
                        // Khoá là tên chiến lược máy chủ nhận.
                        for (final s in {
                          'SMA_CROSS': context.l10n.btSma,
                          'EMA_CROSS': context.l10n.btEma,
                          'RSI_MEAN_REVERSION': context.l10n.btRsi,
                        }.entries) ...[
                          NeuChip(
                            label: s.value,
                            selected: _strategy == s.key,
                            onTap: () => setState(() => _strategy = s.key),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _rule,
                    style: AppTextStyles.label.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      for (final tf in const ['1D', '1W', '1h']) ...[
                        NeuChip(
                          label: tf,
                          selected: _timeframe == tf,
                          onTap: () => setState(() => _timeframe = tf),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    context.l10n.btCapital,
                    style: AppTextStyles.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  InputField(
                    controller: _capital,
                    placeholder: '100.000.000',
                    icon: CupertinoIcons.money_dollar_circle,
                    keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsFormatter()],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: InputField(
                          placeholder: context.l10n.btFast,
                          icon: CupertinoIcons.arrow_right,
                          keyboardType: TextInputType.number,
                          onChanged: (v) => setState(() => _fast = v),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: InputField(
                          placeholder: context.l10n.btSlow,
                          icon: CupertinoIcons.arrow_right_circle,
                          keyboardType: TextInputType.number,
                          onChanged: (v) => setState(() => _slow = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  NeuPressable(
                    height: AppSizes.buttonHeight,
                    radius: AppRadius.pill,
                    onPressed: _loading ? null : _run,
                    child: _loading
                        ? CupertinoActivityIndicator(color: palette.accent)
                        : Text(
                            context.l10n.btRun,
                            style: AppTextStyles.headline.copyWith(
                              color: palette.accent,
                              fontSize: 15,
                            ),
                          ),
                  ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              NeuErrorView(message: l10n.apiError(_error!), onRetry: _run),
            ],
            if (_result != null) ...[
              const SizedBox(height: AppSpacing.md),
              NeuSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.btResult(_result!.totalTrades),
                      style: AppTextStyles.headline.copyWith(
                        color: palette.textPrimary,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.lg,
                      runSpacing: AppSpacing.sm,
                      children: [
                        _MetricTile(
                          label: context.l10n.btReturn,
                          value: MarketFormat.signedPct(
                            _result!.totalReturnPct,
                          ),
                          color: _result!.totalReturnPct >= 0
                              ? market.up
                              : market.down,
                        ),
                        _MetricTile(
                          label: context.l10n.btHold,
                          value: MarketFormat.signedPct(
                            _result!.benchmarkBuyAndHoldReturnPct,
                          ),
                          color: _result!.benchmarkBuyAndHoldReturnPct >= 0
                              ? market.up
                              : market.down,
                        ),
                        _MetricTile(
                          label: context.l10n.btWinRate,
                          value:
                              '${MarketFormat.decimal(_result!.winRatePct, 1)} %',
                          color: palette.textPrimary,
                        ),
                        _MetricTile(
                          label: context.l10n.btDrawdown,
                          value: MarketFormat.signedPct(
                            -_result!.maxDrawdownPct.abs(),
                          ),
                          color: palette.danger,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      height: 160,
                      child: EquityCurveChart(
                        points: _result!.equityCurve,
                        color: palette.accent,
                        baseline: _result!.initialCapital,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const DisclaimerFooter(),
                  ],
                ),
              ),
              if (_result!.trades.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                NeuSectionCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Text(
                          context.l10n.btTrades,
                          style: AppTextStyles.headline.copyWith(
                            color: palette.textPrimary,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      for (final t in _result!.trades.take(20))
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: palette.outline),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${MarketFormat.price(t.entryPrice)} → ${MarketFormat.price(t.exitPrice)}',
                                      style: AppTextStyles.labelNumber.copyWith(
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      '${_tradeTime(t.entryTime)} → ${_tradeTime(t.exitTime)}',
                                      style: AppTextStyles.caption.copyWith(
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                MarketFormat.signedPct(
                                  t.returnPct,
                                  withArrow: true,
                                ),
                                style: AppTextStyles.labelNumber.copyWith(
                                  color: t.returnPct >= 0
                                      ? market.up
                                      : market.down,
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
            const SizedBox(height: AppSpacing.md),
            const DisclaimerFooter(),
          ],
        ),
      ),
    );
  }
}

/// Khung 1h có giờ trong ngày, các khung còn lại chỉ cần ngày.
String _tradeTime(String value) {
  final time = DateTime.tryParse(value);
  if (time == null) return value;
  return time.hour == 0 && time.minute == 0
      ? MarketFormat.isoDate(value)
      : MarketFormat.dateTime(time);
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: context.palette.textSecondary,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.headline.copyWith(
            color: color,
            fontSize: 15,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
