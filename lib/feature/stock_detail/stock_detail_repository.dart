import 'dart:math' as math;

import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/widget/chart/candle_chart.dart';
import 'package:dio/dio.dart';

class StockSession {
  const StockSession({
    required this.tradingDate,
    required this.close,
    required this.adjustedClose,
    this.reference,
    this.ceiling,
    this.floorPrice,
    this.foreignBuy,
    this.foreignSell,
    this.volume,
    this.value,
  });

  final String tradingDate;
  final double close;
  final double adjustedClose;
  final double? reference;
  final double? ceiling;
  final double? floorPrice;
  final int? foreignBuy;
  final int? foreignSell;
  final int? volume;
  final double? value;

  factory StockSession.fromJson(Map<String, dynamic> json) => StockSession(
    tradingDate: json['tradingDate']?.toString() ?? '',
    close: (json['close'] as num?)?.toDouble() ?? 0,
    adjustedClose: (json['adjustedClose'] as num?)?.toDouble() ?? 0,
    reference: (json['reference'] as num?)?.toDouble(),
    ceiling: (json['ceiling'] as num?)?.toDouble(),
    floorPrice: (json['floorPrice'] as num?)?.toDouble(),
    foreignBuy: (json['foreignBuy'] as num?)?.toInt(),
    foreignSell: (json['foreignSell'] as num?)?.toInt(),
    volume: (json['volume'] as num?)?.toInt(),
    value: (json['value'] as num?)?.toDouble(),
  );
}

class SessionQuality {
  const SessionQuality({
    required this.date,
    required this.status,
    required this.bars,
    required this.repairs,
    this.volumeMatches,
    this.ohlcMatches,
  });

  final String date;
  final String status;
  final int bars;
  final int repairs;
  final bool? volumeMatches;
  final bool? ohlcMatches;

  factory SessionQuality.fromJson(Map<String, dynamic> json) => SessionQuality(
    date: json['date']?.toString() ?? '',
    status: json['status']?.toString() ?? '',
    bars: (json['bars'] as num?)?.toInt() ?? 0,
    repairs: (json['repairs'] as num?)?.toInt() ?? 0,
    volumeMatches: json['volumeMatches'] as bool?,
    ohlcMatches: json['ohlcMatches'] as bool?,
  );
}

class Valuation {
  const Valuation({
    required this.code,
    this.priceDate,
    this.closePrice,
    this.outstandingShares,
    this.marketCap,
    this.latestFiscalDate,
    this.eps,
    this.bvps,
    this.pe,
    this.pb,
    this.roePct,
    this.dataStatus,
  });

  final String code;
  final String? priceDate;
  final double? closePrice;
  final int? outstandingShares;
  final double? marketCap;
  final String? latestFiscalDate;
  final double? eps;
  final double? bvps;
  final double? pe;
  final double? pb;
  final double? roePct;
  final String? dataStatus;

  factory Valuation.fromJson(Map<String, dynamic> json) => Valuation(
    code: json['code']?.toString() ?? '',
    priceDate: json['priceDate']?.toString(),
    closePrice: (json['closePrice'] as num?)?.toDouble(),
    outstandingShares: (json['outstandingShares'] as num?)?.toInt(),
    marketCap: (json['marketCap'] as num?)?.toDouble(),
    latestFiscalDate: json['latestFiscalDate']?.toString(),
    eps: (json['eps'] as num?)?.toDouble(),
    bvps: (json['bvps'] as num?)?.toDouble(),
    pe: (json['pe'] as num?)?.toDouble(),
    pb: (json['pb'] as num?)?.toDouble(),
    roePct: (json['roePct'] as num?)?.toDouble(),
    dataStatus: json['dataStatus']?.toString(),
  );
}

class StatementRow {
  const StatementRow({
    required this.period,
    required this.fiscalDate,
    required this.statement,
    required this.model,
    required this.item,
    required this.label,
    this.amount,
  });

  final String period;
  final String fiscalDate;
  final String statement;
  final int model;
  final int item;
  final String label;
  final double? amount;

  factory StatementRow.fromJson(Map<String, dynamic> json) => StatementRow(
    period: json['period']?.toString() ?? '',
    fiscalDate: json['fiscalDate']?.toString() ?? '',
    statement: json['statement']?.toString() ?? '',
    model: (json['model'] as num?)?.toInt() ?? 0,
    item: (json['item'] as num?)?.toInt() ?? 0,
    label: json['label']?.toString() ?? '',
    amount: (json['amount'] as num?)?.toDouble(),
  );
}

class Disclosure {
  const Disclosure({
    required this.eventType,
    required this.description,
    this.disclosed,
    this.effective,
    this.dividend,
    this.ratio,
  });

  final String eventType;
  final String description;
  final String? disclosed;
  final String? effective;
  final double? dividend;
  final double? ratio;

  factory Disclosure.fromJson(Map<String, dynamic> json) => Disclosure(
    eventType: json['eventType']?.toString() ?? '',
    description: json['description']?.toString() ?? '',
    disclosed: json['disclosed']?.toString(),
    effective: json['effective']?.toString(),
    dividend: (json['dividend'] as num?)?.toDouble(),
    ratio: (json['ratio'] as num?)?.toDouble(),
  );
}

class ShareCount {
  const ShareCount({required this.reportDate, required this.outstanding});

  final String reportDate;
  final int outstanding;

  factory ShareCount.fromJson(Map<String, dynamic> json) => ShareCount(
    reportDate: json['reportDate']?.toString() ?? '',
    outstanding: (json['outstanding'] as num?)?.toInt() ?? 0,
  );
}

class IndicatorPoint {
  const IndicatorPoint({required this.time, required this.values});

  final DateTime time;
  final Map<String, double> values;

  factory IndicatorPoint.fromJson(Map<String, dynamic> json) {
    final raw = (json['values'] as Map?) ?? const {};
    final map = <String, double>{};
    for (final entry in raw.entries) {
      if (entry.value is num) {
        map[entry.key.toString()] = (entry.value as num).toDouble();
      }
    }
    return IndicatorPoint(
      time: DateTime.tryParse(json['time']?.toString() ?? '') ?? DateTime.now(),
      values: map,
    );
  }
}

class IndicatorSeries {
  const IndicatorSeries({
    required this.indicator,
    required this.period,
    required this.points,
  });

  final String indicator;
  final int period;
  final List<IndicatorPoint> points;

  factory IndicatorSeries.fromJson(Map<String, dynamic> json) =>
      IndicatorSeries(
        indicator: json['indicator']?.toString() ?? '',
        period: (json['period'] as num?)?.toInt() ?? 14,
        points: ((json['points'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => IndicatorPoint.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}

class IndicatorSummary {
  const IndicatorSummary({
    this.rsi14,
    this.sma20,
    this.sma50,
    this.ema12,
    this.ema26,
    this.macd,
    this.macdSignal,
    this.signal,
  });

  final double? rsi14;
  final double? sma20;
  final double? sma50;
  final double? ema12;
  final double? ema26;
  final double? macd;
  final double? macdSignal;
  final String? signal;

  factory IndicatorSummary.fromJson(Map<String, dynamic> json) =>
      IndicatorSummary(
        rsi14: (json['rsi14'] as num?)?.toDouble(),
        sma20: (json['sma20'] as num?)?.toDouble(),
        sma50: (json['sma50'] as num?)?.toDouble(),
        ema12: (json['ema12'] as num?)?.toDouble(),
        ema26: (json['ema26'] as num?)?.toDouble(),
        macd: (json['macd'] as num?)?.toDouble(),
        macdSignal: (json['macdSignal'] as num?)?.toDouble(),
        signal: json['signal']?.toString(),
      );
}

class StockDetailData {
  const StockDetailData({
    required this.code,
    required this.name,
    required this.exchange,
    this.close,
    this.changePct,
    this.latestSession,
    this.valuation,
    this.indicators,
    this.recentEvents = const [],
    this.latestShares,
  });

  final String code;
  final String name;
  final String exchange;
  final double? close;
  final double? changePct;
  final StockSession? latestSession;
  final Valuation? valuation;
  final IndicatorSummary? indicators;
  final List<Disclosure> recentEvents;
  final ShareCount? latestShares;

  factory StockDetailData.fromJson(Map<String, dynamic> json) =>
      StockDetailData(
        code: json['code']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        exchange: json['exchange']?.toString() ?? '',
        close: (json['close'] as num?)?.toDouble(),
        changePct: (json['changePct'] as num?)?.toDouble(),
        latestSession: json['latestSession'] is Map
            ? StockSession.fromJson(
                Map<String, dynamic>.from(json['latestSession'] as Map),
              )
            : null,
        valuation: json['valuation'] is Map
            ? Valuation.fromJson(
                Map<String, dynamic>.from(json['valuation'] as Map),
              )
            : null,
        indicators: json['indicators'] is Map
            ? IndicatorSummary.fromJson(
                Map<String, dynamic>.from(json['indicators'] as Map),
              )
            : null,
        recentEvents: ((json['recentEvents'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => Disclosure.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        latestShares: json['latestShares'] is Map
            ? ShareCount.fromJson(
                Map<String, dynamic>.from(json['latestShares'] as Map),
              )
            : null,
      );
}

class ReplayFrame {
  const ReplayFrame({
    required this.step,
    required this.bar,
    this.sma20,
    this.rsi14,
  });

  final int step;
  final ChartBar bar;
  final double? sma20;
  final double? rsi14;

  factory ReplayFrame.fromJson(Map<String, dynamic> json) => ReplayFrame(
    step: (json['step'] as num?)?.toInt() ?? 0,
    bar: ChartBar(
      time: DateTime.tryParse(json['time']?.toString() ?? '') ?? DateTime.now(),
      open: (json['open'] as num?)?.toDouble() ?? 0,
      high: (json['high'] as num?)?.toDouble() ?? 0,
      low: (json['low'] as num?)?.toDouble() ?? 0,
      close: (json['close'] as num?)?.toDouble() ?? 0,
      volume: (json['volume'] as num?)?.toInt() ?? 0,
    ),
    sma20: (json['sma20'] as num?)?.toDouble(),
    rsi14: (json['rsi14'] as num?)?.toDouble(),
  );
}

class ReplayData {
  const ReplayData({
    required this.code,
    required this.timeframe,
    required this.warmupBars,
    required this.totalFrames,
    required this.frames,
  });

  final String code;
  final String timeframe;
  final int warmupBars;
  final int totalFrames;
  final List<ReplayFrame> frames;

  factory ReplayData.fromJson(Map<String, dynamic> json) => ReplayData(
    code: json['code']?.toString() ?? '',
    timeframe: json['timeframe']?.toString() ?? '1D',
    warmupBars: (json['warmupBars'] as num?)?.toInt() ?? 0,
    totalFrames: (json['totalFrames'] as num?)?.toInt() ?? 0,
    frames: ((json['frames'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => ReplayFrame.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
}

class BacktestTrade {
  const BacktestTrade({
    required this.entryTime,
    required this.entryPrice,
    required this.exitTime,
    required this.exitPrice,
    required this.returnPct,
    required this.reason,
  });

  final String entryTime;
  final double entryPrice;
  final String exitTime;
  final double exitPrice;
  final double returnPct;
  final String reason;

  factory BacktestTrade.fromJson(Map<String, dynamic> json) => BacktestTrade(
    entryTime: json['entryTime']?.toString() ?? '',
    entryPrice: (json['entryPrice'] as num?)?.toDouble() ?? 0,
    exitTime: json['exitTime']?.toString() ?? '',
    exitPrice: (json['exitPrice'] as num?)?.toDouble() ?? 0,
    returnPct: (json['returnPct'] as num?)?.toDouble() ?? 0,
    reason: json['reason']?.toString() ?? '',
  );
}

/// Một tín hiệu tại phiên vào lệnh, chỉ tính từ dữ liệu tới phiên đó.
class SimSignal {
  const SimSignal({
    required this.source,
    required this.id,
    required this.name,
    required this.call,
    this.value,
    this.rank,
    this.total,
    this.horizon,
  });

  /// INDICATOR, ML hoặc DL.
  final String source;
  final String id;
  final String name;

  /// BUY, SELL hoặc NEUTRAL.
  final String call;
  final double? value;
  final int? rank;
  final int? total;
  final int? horizon;

  factory SimSignal.fromJson(Map<String, dynamic> json) => SimSignal(
    source: json['source']?.toString() ?? '',
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    call: json['call']?.toString() ?? 'NEUTRAL',
    value: (json['value'] as num?)?.toDouble(),
    rank: (json['rank'] as num?)?.toInt(),
    total: (json['total'] as num?)?.toInt(),
    horizon: (json['horizon'] as num?)?.toInt(),
  );
}

class TradeSimulation {
  const TradeSimulation({
    required this.date,
    required this.entryPrice,
    required this.signals,
    required this.future,
  });

  final String date;
  final double entryPrice;
  final List<SimSignal> signals;

  /// Giá đóng cửa các phiên sau phiên vào lệnh, theo thứ tự thời gian.
  final List<({String date, double close})> future;

  factory TradeSimulation.fromJson(Map<String, dynamic> json) =>
      TradeSimulation(
        date: json['date']?.toString() ?? '',
        entryPrice: (json['entryPrice'] as num?)?.toDouble() ?? 0,
        signals: [
          for (final s in (json['signals'] as List?) ?? const [])
            SimSignal.fromJson(Map<String, dynamic>.from(s as Map)),
        ],
        future: [
          for (final s in (json['future'] as List?) ?? const [])
            (
              date: (s as Map)['date']?.toString() ?? '',
              close: (s['close'] as num?)?.toDouble() ?? 0,
            ),
        ],
      );
}

class BacktestResult {
  const BacktestResult({
    required this.code,
    required this.strategy,
    required this.timeframe,
    required this.initialCapital,
    required this.finalEquity,
    required this.totalReturnPct,
    required this.benchmarkBuyAndHoldReturnPct,
    required this.totalTrades,
    required this.winningTrades,
    required this.winRatePct,
    required this.maxDrawdownPct,
    required this.trades,
    required this.equityCurve,
  });

  final String code;
  final String strategy;
  final String timeframe;
  final double initialCapital;
  final double finalEquity;
  final double totalReturnPct;
  final double benchmarkBuyAndHoldReturnPct;
  final int totalTrades;
  final int winningTrades;
  final double winRatePct;
  final double maxDrawdownPct;
  final List<BacktestTrade> trades;
  final List<double> equityCurve;

  factory BacktestResult.fromJson(Map<String, dynamic> json) => BacktestResult(
    code: json['code']?.toString() ?? '',
    strategy: json['strategy']?.toString() ?? '',
    timeframe: json['timeframe']?.toString() ?? '1D',
    initialCapital: (json['initialCapital'] as num?)?.toDouble() ?? 0,
    finalEquity: (json['finalEquity'] as num?)?.toDouble() ?? 0,
    totalReturnPct: (json['totalReturnPct'] as num?)?.toDouble() ?? 0,
    benchmarkBuyAndHoldReturnPct:
        (json['benchmarkBuyAndHoldReturnPct'] as num?)?.toDouble() ?? 0,
    totalTrades: (json['totalTrades'] as num?)?.toInt() ?? 0,
    winningTrades: (json['winningTrades'] as num?)?.toInt() ?? 0,
    winRatePct: (json['winRatePct'] as num?)?.toDouble() ?? 0,
    maxDrawdownPct: (json['maxDrawdownPct'] as num?)?.toDouble() ?? 0,
    trades: ((json['trades'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => BacktestTrade.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    equityCurve: ((json['equityCurve'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => (e['equity'] as num?)?.toDouble() ?? 0)
        .toList(),
  );
}

class StockDetailRepository {
  StockDetailRepository(this._dio);

  final Dio _dio;

  Future<StockDetailData> fetchDetail(String code) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.stockDetail(code.toUpperCase()),
      );
      return StockDetailData.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<ChartBar>> fetchChart(
    String code, {
    String timeframe = '1D',
    bool adjusted = true,
    String? to,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.stockChart(code.toUpperCase()),
        queryParameters: {
          'timeframe': timeframe,
          'to': ?to,
          'adjusted': adjusted,
        },
      );
      final rawBars = (res.data?['bars'] as List?) ?? const [];
      return rawBars.whereType<Map>().map((b) {
        final m = Map<String, dynamic>.from(b);
        final open = (m['open'] as num?)?.toDouble() ?? 0;
        final close = (m['close'] as num?)?.toDouble() ?? 0;
        final high = (m['high'] as num?)?.toDouble() ?? 0;
        final low = (m['low'] as num?)?.toDouble() ?? 0;
        return ChartBar(
          time:
              DateTime.tryParse(m['time']?.toString() ?? '') ?? DateTime.now(),
          open: open,
          // Kho có phiên ghi cao/thấp bằng 0, vẽ nguyên thì trục giá tụt về 0.
          high: high > 0 ? high : math.max(open, close),
          low: low > 0 ? low : math.min(open, close),
          close: close,
          volume: (m['volume'] as num?)?.toInt() ?? 0,
        );
      }).toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<IndicatorSeries> fetchIndicator(
    String code, {
    required String name,
    int period = 14,
    String timeframe = '1D',
    bool adjusted = true,
    String? to,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.stockIndicators(code.toUpperCase()),
        queryParameters: {
          // Tên trên nút khác tên máy chủ nhận ở ba chỉ báo này.
          'name': switch (name) {
            'BOLLINGER' => 'BB',
            'STOCHASTIC' => 'STOCH',
            'MOMENTUM' => 'MOM',
            _ => name,
          },
          'period': period,
          'timeframe': timeframe,
          'to': ?to,
          'adjusted': adjusted,
        },
      );
      return IndicatorSeries.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<IndicatorSummary> fetchIndicatorSummary(
    String code, {
    String timeframe = '1D',
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.stockIndicatorsSummary(code.toUpperCase()),
        queryParameters: {'timeframe': timeframe},
      );
      return IndicatorSummary.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<ReplayData> fetchReplay(
    String code, {
    String timeframe = '1D',
    int warmup = 50,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.stockReplay(code.toUpperCase()),
        queryParameters: {'timeframe': timeframe, 'warmup': warmup},
      );
      return ReplayData.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Valuation> fetchValuation(String code) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.stockValuation(code.toUpperCase()),
      );
      return Valuation.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<StatementRow>> fetchStatements(
    String code, {
    String period = 'QUARTER',
  }) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        ApiEndpoints.stockStatements(code.toUpperCase()),
        queryParameters: {'period': period},
      );
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => StatementRow.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<Disclosure>> fetchEvents(String code) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        ApiEndpoints.stockEvents(code.toUpperCase()),
      );
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => Disclosure.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<ShareCount>> fetchShares(String code) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        ApiEndpoints.stockShares(code.toUpperCase()),
      );
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => ShareCount.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<StockSession>> fetchSessions(String code) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        ApiEndpoints.stockSessions(code.toUpperCase()),
      );
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => StockSession.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<SessionQuality>> fetchQuality(
    String code, {
    required String from,
    required String to,
  }) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        ApiEndpoints.stockQuality(code.toUpperCase()),
        queryParameters: {'from': from, 'to': to},
      );
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => SessionQuality.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<TradeSimulation> fetchSimulation(String code, String date) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.stockSimulate(code.toUpperCase()),
        queryParameters: {'date': date},
      );
      return TradeSimulation.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<BacktestResult> runBacktest({
    required String code,
    required String strategy,
    String timeframe = '1D',
    required double initialCapital,
    int? fastPeriod,
    int? slowPeriod,
    double? oversold,
    double? overbought,
    double feePct = 0.15,
    String? from,
    String? to,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.backtest,
        data: {
          'code': code.toUpperCase(),
          'strategy': strategy,
          'timeframe': timeframe,
          'initialCapital': initialCapital,
          'fastPeriod': ?fastPeriod,
          'slowPeriod': ?slowPeriod,
          'oversold': ?oversold,
          'overbought': ?overbought,
          'feePct': feePct,
          'from': ?from,
          'to': ?to,
          'adjusted': true,
        },
      );
      return BacktestResult.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
