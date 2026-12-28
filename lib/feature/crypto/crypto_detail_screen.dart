import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';

import 'dart:async';

import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/chart/candle_chart.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/forecast/forecast_card.dart';
import 'package:byte_trading_mobile/feature/forecast/forecast_repository.dart';
import 'package:byte_trading_mobile/feature/stock_detail/stock_detail_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Giá mới nhất nằm trong nến cuối (nến đang chạy).
List<ChartBar> withPrice(List<ChartBar> bars, double price) {
  if (bars.isEmpty) return bars;
  final last = bars.last;
  return [
    ...bars.take(bars.length - 1),
    ChartBar(
      time: last.time,
      open: last.open,
      high: price > last.high ? price : last.high,
      low: price < last.low ? price : last.low,
      close: price,
      volume: last.volume,
    ),
  ];
}

class CryptoDetailScreen extends StatefulWidget {
  const CryptoDetailScreen({
    super.key,
    required this.code,
    required this.repository,
    required this.charts,
    required this.wsHub,
  });

  final String code;
  final ForecastRepository repository;
  final StockDetailRepository charts;
  final MarketWsHub wsHub;

  @override
  State<CryptoDetailScreen> createState() => _CryptoDetailScreenState();
}

class _CryptoDetailScreenState extends State<CryptoDetailScreen> {
  static const _timeframes = ['1D', '1W', '1M'];

  String _timeframe = '1D';
  List<ChartBar>? _bars;
  bool _failed = false;
  double? _price;
  Timer? _reload;
  StreamSubscription<PriceTick>? _sub;

  Future<void> _load() async {
    final timeframe = _timeframe;
    try {
      final bars = await widget.charts.fetchChart(
        widget.code,
        timeframe: timeframe,
      );
      if (mounted && timeframe == _timeframe) {
        setState(() {
          _bars = bars;
          _failed = false;
        });
      }
    } catch (_) {
      // Đang có biểu đồ thì giữ nguyên, lần sau thử lại.
      if (mounted && timeframe == _timeframe && _bars == null) {
        setState(() => _failed = true);
      }
    }
  }

  void _select(String timeframe) {
    setState(() {
      _timeframe = timeframe;
      _bars = null;
      _failed = false;
    });
    _load();
  }

  @override
  void initState() {
    super.initState();
    _sub = widget.wsHub.tickStream.listen((tick) {
      if (tick.code != widget.code) return;
      final bars = _bars;
      setState(() {
        _price = tick.close;
        if (bars != null) _bars = withPrice(bars, tick.close);
      });
    });
    widget.wsHub.subscribe([widget.code]);
    _load();
    // Nến mới sang ngày và khối lượng chỉ máy chủ mới biết.
    _reload = Timer.periodic(const Duration(seconds: 30), (_) => _load());
  }

  @override
  void dispose() {
    _sub?.cancel();
    _reload?.cancel();
    widget.wsHub.unsubscribe([widget.code]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        backgroundColor: palette.background,
        border: null,
        middle: Text(widget.code),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          children: [
            Text(
              _price == null
                  ? context.l10n.cryptoWaiting
                  : MarketFormat.usdt(_price),
              style: AppTextStyles.displayPrice.copyWith(
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            NeuSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      for (final tf in _timeframes) ...[
                        NeuChip(
                          label: tf,
                          height: 28,
                          selected: _timeframe == tf,
                          onTap: () => _select(tf),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (_failed)
                    NeuErrorView(
                      message: context.l10n.chartLoadFailed,
                      onRetry: () => _select(_timeframe),
                    )
                  else if (_bars == null)
                    const NeuSkeleton(height: 280)
                  else
                    CandleChart(
                      bars: _bars!,
                      axisFormat: MarketFormat.usdtAxis,
                      priceFormat: MarketFormat.usdtAxis,
                    ),
                  Text(
                    context.l10n.cryptoUtc,
                    style: AppTextStyles.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ForecastCard(
              code: widget.code,
              repository: widget.repository,
              crypto: true,
            ),
          ],
        ),
      ),
    );
  }
}
