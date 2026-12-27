import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:dio/dio.dart';

double _double(Object? v) => (v as num?)?.toDouble() ?? 0;

class Position {
  Position.fromJson(Map<String, dynamic> json)
    : symbol = json['symbol']?.toString() ?? '',
      name = json['name']?.toString(),
      quantity = (json['quantity'] as num?)?.toInt() ?? 0,
      averageCost = _double(json['averageCost']),
      price = _double(json['price']),
      marketValue = _double(json['marketValue']),
      pnl = _double(json['pnl']),
      pnlPct = _double(json['pnlPct']);

  final String symbol;
  final String? name;
  final int quantity;
  final double averageCost;
  final double price;
  final double marketValue;
  final double pnl;
  final double pnlPct;
}

class PortfolioTrade {
  PortfolioTrade.fromJson(Map<String, dynamic> json)
    : id = json['id']?.toString() ?? '',
      symbol = json['symbol']?.toString() ?? '',
      buy = json['side'] == 'BUY',
      quantity = (json['quantity'] as num?)?.toInt() ?? 0,
      price = _double(json['price']),
      tradeDate = json['tradeDate']?.toString();

  final String id;
  final String symbol;
  final bool buy;
  final int quantity;
  final double price;
  final String? tradeDate;
}

class PortfolioData {
  PortfolioData.fromJson(Map<String, dynamic> json)
    : marketValue = _double(json['marketValue']),
      cost = _double(json['cost']),
      pnl = _double(json['pnl']),
      realized = _double(json['realized']),
      positions = _list(json['positions'], Position.fromJson),
      trades = _list(json['trades'], PortfolioTrade.fromJson);

  final double marketValue;
  final double cost;
  final double pnl;
  final double realized;
  final List<Position> positions;
  final List<PortfolioTrade> trades;
}

class PortfolioPoint {
  PortfolioPoint.fromJson(Map<String, dynamic> json)
    : pnl = _double(json['pnl']),
      benchmarkPnl = (json['benchmarkPnl'] as num?)?.toDouble();

  final double pnl;

  /// Null khi kho chưa có VNINDEX ở ngày giao dịch.
  final double? benchmarkPnl;
}

/// Một điểm đáng chú ý của danh mục, do máy chủ tính bằng quy tắc cố định.
class PortfolioFinding {
  PortfolioFinding.fromJson(Map<String, dynamic> json)
    : kind = json['kind']?.toString() ?? '',
      level = json['level']?.toString() ?? '',
      subject = json['subject']?.toString() ?? '',
      value = (json['value'] as num?)?.toDouble(),
      amount = (json['amount'] as num?)?.toDouble();

  final String kind;
  final String level;

  /// Mã hoặc tên ngành.
  final String subject;
  final double? value;
  final double? amount;
}

class PortfolioReview {
  PortfolioReview.fromJson(Map<String, dynamic> json)
    : findings = _list(json['findings'], PortfolioFinding.fromJson),
      comment = json['comment']?.toString();

  final List<PortfolioFinding> findings;

  /// Lời giải thích của AI; null khi AI đang hết lượt.
  final String? comment;
}

List<T> _list<T>(Object? json, T Function(Map<String, dynamic>) parse) => [
  for (final e in json as List? ?? const [])
    if (e is Map) parse(Map<String, dynamic>.from(e)),
];

class PortfolioRepository {
  PortfolioRepository(this._dio);

  final Dio _dio;

  Future<PortfolioData> fetch() => _call(
    () => _dio.get<Map<String, dynamic>>(ApiEndpoints.portfolio),
    (data) => PortfolioData.fromJson(data ?? const {}),
  );

  Future<List<PortfolioPoint>> fetchHistory() => _call(
    () => _dio.get<List<dynamic>>(ApiEndpoints.portfolioHistory),
    (data) => _list(data, PortfolioPoint.fromJson),
  );

  Future<PortfolioReview> review() => _call(
    () => _dio.post<Map<String, dynamic>>(
      ApiEndpoints.portfolioReview,
      // Mô hình có thể phải viết lại một lần.
      options: Options(receiveTimeout: const Duration(seconds: 60)),
    ),
    (data) => PortfolioReview.fromJson(data ?? const {}),
  );

  /// [price] và [date] bỏ trống: giá thị trường, hôm nay.
  Future<void> record({
    required String symbol,
    required bool buy,
    required int quantity,
    double? price,
    String? date,
  }) => _call(
    () => _dio.post<Map<String, dynamic>>(
      ApiEndpoints.portfolioTrades,
      data: {
        'symbol': symbol,
        'side': buy ? 'BUY' : 'SELL',
        'quantity': quantity,
        'price': ?price,
        'tradeDate': ?date,
      },
    ),
    (_) {},
  );

  Future<void> delete(String id) => _call(
    () => _dio.delete<Map<String, dynamic>>(ApiEndpoints.portfolioTrade(id)),
    (_) {},
  );

  Future<R> _call<T, R>(
    Future<Response<T>> Function() send,
    R Function(T? data) parse,
  ) async {
    try {
      return parse((await send()).data);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
