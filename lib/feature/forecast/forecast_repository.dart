import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:dio/dio.dart';

double? _num(Object? v) => (v as num?)?.toDouble();

class ForecastItem {
  const ForecastItem({
    required this.horizon,
    this.direction,
    this.confidence,
    this.price,
    this.changePct,
    this.low,
    this.high,
  });

  final int horizon;

  /// UP, DOWN, FLAT; `null` ở mốc chỉ có khoảng giá.
  final String? direction;
  final double? confidence;
  final double? price;
  final double? changePct;
  final double? low;
  final double? high;

  factory ForecastItem.fromJson(Map<String, dynamic> json) => ForecastItem(
    horizon: (json['horizon'] as num).toInt(),
    direction: json['direction']?.toString(),
    confidence: _num(json['confidence']),
    price: _num(json['price']),
    changePct: _num(json['changePct']),
    low: _num(json['low']),
    high: _num(json['high']),
  );
}

class Forecast {
  const Forecast({
    this.model,
    this.baseDate,
    this.createdAt,
    this.stale = false,
    this.items = const [],
  });

  final String? model;
  final DateTime? baseDate;
  final DateTime? createdAt;
  final bool stale;
  final List<ForecastItem> items;

  factory Forecast.fromJson(Map<String, dynamic> json) => Forecast(
    model: json['model']?.toString(),
    baseDate: DateTime.tryParse(json['baseDate']?.toString() ?? ''),
    createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    stale: json['stale'] == true,
    items: ((json['items'] as List?) ?? const [])
        .map((e) => ForecastItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
  );
}

class BacktestRow {
  const BacktestRow({
    required this.group,
    required this.horizon,
    required this.model,
    this.mae,
    this.directionAcc,
    this.coverage,
  });

  final String group;
  final int horizon;

  /// lgbm, naive (giữ nguyên giá) hoặc ma (trung bình động).
  final String model;
  final double? mae;
  final double? directionAcc;
  final double? coverage;

  factory BacktestRow.fromJson(Map<String, dynamic> json) => BacktestRow(
    group: json['group']?.toString() ?? '',
    horizon: (json['horizon'] as num).toInt(),
    model: json['model']?.toString() ?? '',
    mae: _num(json['mae']),
    directionAcc: _num(json['directionAcc']),
    coverage: _num(json['coverage']),
  );
}

class LiveRow {
  const LiveRow({required this.horizon, required this.rows, this.hitRate});

  final int horizon;
  final int rows;
  final double? hitRate;

  factory LiveRow.fromJson(Map<String, dynamic> json) => LiveRow(
    horizon: (json['horizon'] as num).toInt(),
    rows: (json['rows'] as num).toInt(),
    hitRate: _num(json['hitRate']),
  );
}

/// Trong bài thi 2026, những lần AI nói [direction] thì giá thật đi hướng nào (%).
class ExamRow {
  const ExamRow({
    required this.horizon,
    required this.direction,
    required this.rows,
    required this.up,
    required this.flat,
    required this.down,
    required this.mae,
    required this.naiveMae,
  });

  final int horizon;
  final String direction;
  final int rows;
  final double up;
  final double flat;
  final double down;

  /// Sai số giá trung bình của AI, và của cách giữ nguyên giá hôm nay (%).
  final double mae;
  final double naiveMae;

  double get hit => switch (direction) {
    'UP' => up,
    'DOWN' => down,
    _ => flat,
  };

  factory ExamRow.fromJson(Map<String, dynamic> json) => ExamRow(
    horizon: (json['horizon'] as num).toInt(),
    direction: json['direction'].toString(),
    rows: (json['rows'] as num).toInt(),
    up: _num(json['up']) ?? 0,
    flat: _num(json['flat']) ?? 0,
    down: _num(json['down']) ?? 0,
    mae: _num(json['mae']) ?? 0,
    naiveMae: _num(json['naiveMae']) ?? 0,
  );
}

/// Trung bình có trọng số của [value] trên [rows].
double examAverage(List<ExamRow> rows, double Function(ExamRow r) value) {
  final total = rows.fold(0, (sum, r) => sum + r.rows);
  if (total == 0) return 0;
  return rows.fold(0.0, (sum, r) => sum + value(r) * r.rows) / total;
}

class ForecastAccuracy {
  const ForecastAccuracy({
    this.backtest = const [],
    this.live = const [],
    this.exam = const [],
  });

  final List<BacktestRow> backtest;
  final List<LiveRow> live;
  final List<ExamRow> exam;

  factory ForecastAccuracy.fromJson(Map<String, dynamic> json) =>
      ForecastAccuracy(
        backtest: ((json['backtest'] as List?) ?? const [])
            .map(
              (e) => BacktestRow.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList(),
        live: ((json['live'] as List?) ?? const [])
            .map((e) => LiveRow.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        exam: [
          for (final e in (json['exam'] as List?) ?? const [])
            ExamRow.fromJson(Map<String, dynamic>.from(e as Map)),
        ],
      );
}

class Coin {
  const Coin({
    required this.code,
    required this.name,
    this.close,
    this.changePct,
  });

  final String code;
  final String name;
  final double? close;
  final double? changePct;

  factory Coin.fromJson(Map<String, dynamic> json) => Coin(
    code: json['code']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    close: _num(json['close']),
    changePct: _num(json['changePct']),
  );
}

class ForecastRepository {
  ForecastRepository(this._dio);

  final Dio _dio;

  Future<Forecast> fetchForecast(String code) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.stockForecast(code.toUpperCase()),
      );
      return Forecast.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// [market] là `stock` hoặc `crypto`.
  Future<ForecastAccuracy> fetchAccuracy(String market) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.forecastAccuracy,
      queryParameters: {'market': market},
    );
    return ForecastAccuracy.fromJson(res.data ?? const {});
  }

  Future<List<Coin>> fetchCoins() async {
    final res = await _dio.get<List<dynamic>>(ApiEndpoints.crypto);
    return (res.data ?? const [])
        .map((e) => Coin.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
