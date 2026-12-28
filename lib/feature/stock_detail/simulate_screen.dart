import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/feature/plan/plan_prompt.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/chip_scroller.dart';

import 'dart:math' as math;

import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/util/thousands_formatter.dart';
import 'package:byte_trading_mobile/core/widget/chart/equity_curve_chart.dart';
import 'package:byte_trading_mobile/core/widget/input_field.dart';
import 'package:byte_trading_mobile/core/widget/market/as_of_date_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/stock_detail/indicator_guide.dart';
import 'package:byte_trading_mobile/feature/stock_detail/stock_detail_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Phí mỗi chiều, bằng mặc định của backtest.
const simFee = 0.0015;

/// Lãi lỗ (tỷ lệ) nếu mua ở [entry] rồi bán ở [exit], đã trừ phí hai chiều.
double simReturn(double entry, double exit) =>
    exit / entry * (1 - simFee) * (1 - simFee) - 1;

/// Tín hiệu đúng khi bảo mua mà có lãi, hoặc bảo đứng ngoài mà giá không tăng.
/// Null khi tín hiệu không nói gì.
bool? simVerdict(String call, double entry, double exit) => switch (call) {
  'BUY' => simReturn(entry, exit) > 0,
  'SELL' => exit <= entry,
  _ => null,
};

class SimulateScreen extends StatefulWidget {
  const SimulateScreen({super.key, required this.code, this.date});

  final String code;
  final DateTime? date;

  @override
  State<SimulateScreen> createState() => _SimulateScreenState();
}

class _SimulateScreenState extends State<SimulateScreen> {
  final _repo = getIt<StockDetailRepository>();
  final _capital = TextEditingController(text: '100.000.000');
  late DateTime _date = widget.date ?? _ago(30);
  TradeSimulation? _sim;
  String? _error;
  bool _loading = false;

  /// Số phiên đã giữ, từ 1.
  int _held = 1;

  /// Bỏ câu trả lời của ngày cũ về muộn.
  int _generation = 0;

  static DateTime _ago(int days) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - days);
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _capital.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _error = null;
      _sim = null;
    });
    try {
      final sim = await _repo.fetchSimulation(widget.code, apiDate(_date)!);
      if (!mounted || generation != _generation) return;
      setState(() {
        _sim = sim;
        _held = 1;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = e is ApiException ? e.l10nKey : 'unknown';
        _loading = false;
      });
    }
  }

  void _setDate(DateTime? date) {
    _date = date ?? _ago(0);
    _load();
  }

  double get _money =>
      (ThousandsFormatter.parse(_capital.text) ?? 100000000).toDouble();

  String _signed(double value) =>
      '${value >= 0 ? '+' : '−'}${MarketFormat.price(value.abs())} đ';

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final sim = _sim;
    final muted = AppTextStyles.label.copyWith(color: palette.textSecondary);

    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        backgroundColor: palette.background,
        border: null,
        middle: Text('${l10n.simTitle} · ${widget.code}'),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          children: [
            NeuSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.simIntro, style: muted),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(child: Text(l10n.simBuyDate, style: muted)),
                      AsOfDateChip(
                        date: _date,
                        emptyLabel: l10n.simToday,
                        onChanged: _setDate,
                      ),
                    ],
                  ),
                  ChipScroller(
                    children: [
                      for (final preset in [
                        (l10n.simAgoWeek, 7),
                        (l10n.simAgoMonth, 30),
                        (l10n.simAgoQuarter, 91),
                        (l10n.simAgoYear, 365),
                      ])
                        NeuChip(
                          label: preset.$1,
                          selected: _date == _ago(preset.$2),
                          onTap: () => _setDate(_ago(preset.$2)),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(l10n.btCapital, style: muted),
                  const SizedBox(height: AppSpacing.xs),
                  InputField(
                    controller: _capital,
                    placeholder: '100.000.000',
                    icon: CupertinoIcons.money_dollar_circle,
                    keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsFormatter()],
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_loading) const NeuSkeleton(height: 220),
            if (_error != null) ApiErrorView(errorKey: _error!, onRetry: _load),
            if (sim != null) ...[
              _result(context, sim),
              const SizedBox(height: AppSpacing.lg),
              _signals(context, sim),
            ],
            const SizedBox(height: AppSpacing.lg),
            const DisclaimerFooter(),
          ],
        ),
      ),
    );
  }

  Widget _result(BuildContext context, TradeSimulation sim) {
    final palette = context.palette;
    final l10n = context.l10n;
    final muted = AppTextStyles.label.copyWith(color: palette.textSecondary);
    final count = sim.future.length;
    final held = math.min(_held, count);
    final bought = l10n.simBought(
      MarketFormat.isoDate(sim.date),
      MarketFormat.price(sim.entryPrice),
    );
    if (count == 0) {
      return NeuSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(bought, style: muted),
            Text(l10n.simNoFuture, style: muted),
          ],
        ),
      );
    }
    final step = sim.future[held - 1];
    final pct = simReturn(sim.entryPrice, step.close);
    final color = pct >= 0 ? context.market.up : context.market.down;

    Widget button(String label, VoidCallback? onTap) => Expanded(
      child: NeuPressable(
        height: AppSizes.buttonHeight,
        radius: AppRadius.pill,
        onPressed: onTap,
        child: Text(
          label,
          style: AppTextStyles.label.copyWith(
            color: onTap == null ? palette.textSecondary : palette.accent,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );

    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(bought, style: muted),
          Text(
            l10n.simSoldAt(
              held,
              MarketFormat.isoDate(step.date),
              MarketFormat.price(step.close),
            ),
            style: muted,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${_signed(_money * pct)}  (${MarketFormat.signedPct(pct * 100)})',
            style: AppTextStyles.headline.copyWith(color: color, fontSize: 20),
          ),
          Text(
            l10n.simValueNow('${MarketFormat.price(_money * (1 + pct))} đ'),
            style: muted,
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 120,
            child: EquityCurveChart(
              points: [
                _money,
                for (final s in sim.future.take(held))
                  _money * (1 + simReturn(sim.entryPrice, s.close)),
              ],
              color: color,
              baseline: _money,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              button(
                l10n.simPrev,
                held > 1 ? () => setState(() => _held = held - 1) : null,
              ),
              const SizedBox(width: AppSpacing.sm),
              button(
                l10n.simNext,
                held < count ? () => setState(() => _held = held + 1) : null,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ChipScroller(
            children: [
              for (final n in const [1, 3, 5, 10, 20])
                if (n < count)
                  NeuChip(
                    label: l10n.simSessions(n),
                    selected: held == n,
                    onTap: () => setState(() => _held = n),
                  ),
              NeuChip(
                label: l10n.dateLatest,
                selected: held == count,
                onTap: () => setState(() => _held = count),
              ),
            ],
          ),
          Text(
            l10n.simRules,
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _signals(BuildContext context, TradeSimulation sim) {
    final palette = context.palette;
    final l10n = context.l10n;
    final caption = AppTextStyles.caption.copyWith(
      color: palette.textSecondary,
    );
    final count = sim.future.length;

    Widget row(SimSignal signal) {
      // Dự báo giá chấm đúng mốc của nó; các tín hiệu khác theo số phiên đang xem.
      final at = signal.horizon ?? math.min(_held, count);
      final due = count > 0 && at <= count;
      final close = due ? sim.future[at - 1].close : null;
      final verdict = close == null
          ? null
          : simVerdict(signal.call, sim.entryPrice, close);
      final gain = close == null || signal.call != 'BUY'
          ? 0.0
          : _money * simReturn(sim.entryPrice, close);
      final (name, detail) = switch (signal.id) {
        'SMA' => ('SMA 10/30', ''),
        'EMA' => ('EMA 10/30', ''),
        'MACD' => ('MACD 12/26/9', ''),
        'RSI' => ('RSI 14', 'RSI ${MarketFormat.decimal(signal.value, 1)}'),
        'FORECAST' => (
          signal.name,
          l10n.simForecast(
            MarketFormat.signedPct(signal.value),
            signal.horizon ?? 0,
          ),
        ),
        _ => (
          l10n.simMlName(signal.name),
          l10n.simRank(signal.rank ?? 0, signal.total ?? 0),
        ),
      };
      return Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        decoration: BoxDecoration(border: context.rowDivider()),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    signal.source == 'INDICATOR' ||
                            name.startsWith(signal.source)
                        ? name
                        : '${signal.source} · $name',
                    style: AppTextStyles.label.copyWith(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (detail.isNotEmpty) Text(detail, style: caption),
                  Text(switch (signal.call) {
                    'BUY' => l10n.simBuy,
                    'SELL' => l10n.simStayOut,
                    _ => l10n.simNoCall,
                  }, style: caption.copyWith(color: palette.accent)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (!due)
                  Text(l10n.simNotDue(at), style: caption)
                else ...[
                  Text(
                    signal.call == 'BUY' ? _signed(gain) : '0 đ',
                    style: AppTextStyles.labelNumber.copyWith(
                      color: gain > 0
                          ? context.market.up
                          : gain < 0
                          ? context.market.down
                          : palette.textSecondary,
                    ),
                  ),
                  Text(
                    [
                      if (verdict != null)
                        verdict ? '✓ ${l10n.simRight}' : '✗ ${l10n.simWrong}',
                      l10n.simAtSession(at),
                    ].join(' '),
                    style: caption,
                  ),
                ],
              ],
            ),
          ],
        ),
      );
    }

    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.simSignals,
            style: AppTextStyles.headline.copyWith(
              color: palette.textPrimary,
              fontSize: 15,
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => showSignalGuide(context),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.question_circle,
                    size: 16,
                    color: palette.accent,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    l10n.simGuideTitle,
                    style: AppTextStyles.label.copyWith(color: palette.accent),
                  ),
                ],
              ),
            ),
          ),
          for (final signal in sim.signals) row(signal),
          if (sim.signals.every((s) => s.source == 'INDICATOR')) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.simNoMl, style: caption),
          ],
        ],
      ),
    );
  }
}
