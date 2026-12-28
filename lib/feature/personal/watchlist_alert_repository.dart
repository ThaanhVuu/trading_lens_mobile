import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:dio/dio.dart';

class WatchlistItem {
  const WatchlistItem({
    required this.code,
    this.name,
    this.exchange,
    this.close,
    this.changePct,
    this.volume,
    this.position = 0,
  });

  final String code;
  final String? name;
  final String? exchange;
  final double? close;
  final double? changePct;
  final int? volume;
  final int position;

  WatchlistItem copyWithTick(PriceTick tick) => WatchlistItem(
    code: code,
    name: name,
    exchange: exchange ?? tick.exchange,
    close: tick.close,
    changePct: tick.changePct ?? changePct,
    volume: tick.volume > 0 ? tick.volume : volume,
    position: position,
  );

  factory WatchlistItem.fromJson(Map<String, dynamic> json) => WatchlistItem(
    code: (json['code']?.toString() ?? '').toUpperCase(),
    name: json['name']?.toString(),
    exchange: json['exchange']?.toString(),
    close: (json['close'] as num?)?.toDouble(),
    changePct: (json['changePct'] as num?)?.toDouble(),
    volume: (json['volume'] as num?)?.toInt(),
    position: (json['position'] as num?)?.toInt() ?? 0,
  );
}

class Watchlist {
  const Watchlist({
    required this.id,
    required this.name,
    required this.symbolCount,
    required this.items,
  });

  final String id;
  final String name;
  final int symbolCount;
  final List<WatchlistItem> items;

  bool contains(String code) => items.any((i) => i.code == code);

  factory Watchlist.fromJson(Map<String, dynamic> json) => Watchlist(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    symbolCount: (json['symbolCount'] as num?)?.toInt() ?? 0,
    items: ((json['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => WatchlistItem.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
}

/// Ký hiệu hiển thị cho toán tử mà API dùng.
String alertOperatorSymbol(String operator) => switch (operator) {
  'GTE' => '≥',
  'GT' => '>',
  'LTE' => '≤',
  'LT' => '<',
  _ => operator,
};

class AlertCondition {
  const AlertCondition(
    this.metric,
    this.operator,
    this.threshold, [
    this.observed,
  ]);

  final String metric;
  final String operator;
  final double threshold;

  /// Chỉ có trong lịch sử.
  final double? observed;

  static List<AlertCondition> listFrom(Object? json) => [
    for (final c in json as List? ?? const [])
      if (c is Map)
        AlertCondition(
          c['metric']?.toString() ?? '',
          c['operator']?.toString() ?? 'GTE',
          (c['threshold'] as num?)?.toDouble() ?? 0,
          (c['observedValue'] as num?)?.toDouble(),
        ),
  ];

  /// Chỉ có xảy ra hay không, không có ngưỡng.
  static bool isEvent(String metric) =>
      const {'MACD_CROSS_UP', 'MACD_CROSS_DOWN', 'NEWS'}.contains(metric);

  Map<String, dynamic> toJson() => {
    'metric': metric,
    'operator': operator,
    'threshold': threshold,
  };
}

class PriceAlert {
  const PriceAlert({
    required this.id,
    required this.symbol,
    required this.metric,
    required this.operator,
    required this.threshold,
    required this.status,
    this.note,
    this.createdAt,
    this.triggeredAt,
    this.extra = const [],
    this.repeatHours,
  });

  final String id;
  final String symbol;
  final String metric;
  final String operator;
  final double threshold;
  final String status;
  final String? note;
  final DateTime? createdAt;
  final DateTime? triggeredAt;
  final List<AlertCondition> extra;

  /// Sau bao nhiêu giờ thì được báo lại, null là chỉ báo một lần.
  final int? repeatHours;

  factory PriceAlert.fromJson(Map<String, dynamic> json) => PriceAlert(
    id: json['id']?.toString() ?? '',
    symbol: (json['symbol']?.toString() ?? '').toUpperCase(),
    metric: json['metric']?.toString() ?? 'CLOSE',
    operator: json['operator']?.toString() ?? 'GTE',
    threshold: (json['threshold'] as num?)?.toDouble() ?? 0,
    status: json['status']?.toString() ?? 'ACTIVE',
    note: json['note']?.toString(),
    createdAt: json['createdAt'] is String
        ? DateTime.tryParse(json['createdAt'] as String)
        : null,
    triggeredAt: json['triggeredAt'] is String
        ? DateTime.tryParse(json['triggeredAt'] as String)
        : null,
    extra: AlertCondition.listFrom(json['extra']),
    repeatHours: (json['repeatHours'] as num?)?.toInt(),
  );
}

class AlertEvent {
  const AlertEvent({
    required this.id,
    required this.alertId,
    required this.symbol,
    required this.metric,
    required this.operator,
    required this.threshold,
    required this.observedValue,
    this.tradingDate,
    this.triggeredAt,
    this.extra = const [],
  });

  final String id;
  final String alertId;
  final String symbol;
  final String metric;
  final String operator;
  final double threshold;
  final double observedValue;
  final String? tradingDate;
  final DateTime? triggeredAt;
  final List<AlertCondition> extra;

  factory AlertEvent.fromJson(Map<String, dynamic> json) => AlertEvent(
    id: json['id']?.toString() ?? '',
    alertId: json['alertId']?.toString() ?? '',
    symbol: (json['symbol']?.toString() ?? '').toUpperCase(),
    metric: json['metric']?.toString() ?? '',
    operator: json['operator']?.toString() ?? '',
    threshold: (json['threshold'] as num?)?.toDouble() ?? 0,
    observedValue: (json['observedValue'] as num?)?.toDouble() ?? 0,
    tradingDate: json['tradingDate']?.toString(),
    triggeredAt: json['triggeredAt'] is String
        ? DateTime.tryParse(json['triggeredAt'] as String)
        : null,
    extra: AlertCondition.listFrom(json['extra']),
  );
}

class WatchlistAlertRepository {
  WatchlistAlertRepository(this._dio);

  final Dio _dio;

  Future<List<Watchlist>> listWatchlists() async {
    try {
      final res = await _dio.get<List<dynamic>>(ApiEndpoints.watchlists);
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => Watchlist.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Watchlist> createWatchlist(String name) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.watchlists,
        data: {'name': name.trim()},
      );
      return Watchlist.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Watchlist> renameWatchlist(String id, String name) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        ApiEndpoints.watchlistById(id),
        data: {'name': name.trim()},
      );
      return Watchlist.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> deleteWatchlist(String id) async {
    try {
      await _dio.delete<void>(ApiEndpoints.watchlistById(id));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Watchlist> addSymbol(String watchlistId, String symbol) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.watchlistSymbols(watchlistId),
        data: {'symbol': symbol.trim().toUpperCase()},
      );
      return Watchlist.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Watchlist> removeSymbol(String watchlistId, String code) async {
    try {
      final res = await _dio.delete<Map<String, dynamic>>(
        ApiEndpoints.watchlistSymbol(watchlistId, code.toUpperCase()),
      );
      return Watchlist.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<PriceAlert>> listAlerts() async {
    try {
      final res = await _dio.get<List<dynamic>>(ApiEndpoints.alerts);
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => PriceAlert.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<PriceAlert> createAlert({
    required String symbol,
    required String metric,
    required String operator,
    required double threshold,
    String? note,
    List<AlertCondition> extra = const [],
    int? repeatHours,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.alerts,
        data: {
          'symbol': symbol.trim().toUpperCase(),
          'metric': metric,
          'operator': operator,
          'threshold': threshold,
          if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
          'repeatHours': ?repeatHours,
          if (extra.isNotEmpty) 'extra': [for (final c in extra) c.toJson()],
        },
      );
      return PriceAlert.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<PriceAlert> updateAlertStatus(String id, String status) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(
        ApiEndpoints.alertStatus(id),
        data: {'status': status},
      );
      return PriceAlert.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> deleteAlert(String id) async {
    try {
      await _dio.delete<void>(ApiEndpoints.alertById(id));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<AlertEvent>> listAlertEvents({int limit = 50}) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        ApiEndpoints.alertEvents,
        queryParameters: {'limit': limit},
      );
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => AlertEvent.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Link mở bot Telegram kèm mã liên kết dùng một lần.
  Future<String> createTelegramLink() async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.telegramLink,
      );
      return res.data?['url']?.toString() ?? '';
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<int> evaluateAlerts() async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.alertEvaluate,
      );
      return (res.data?['triggered'] as num?)?.toInt() ?? 0;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
