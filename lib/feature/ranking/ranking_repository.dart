import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:dio/dio.dart';

class ModelMetrics {
  const ModelMetrics({
    required this.cagr,
    required this.sharpe,
    required this.maxDrawdown,
  });

  final double cagr;
  final double sharpe;
  final double maxDrawdown;

  static ModelMetrics? fromJson(Object? json) {
    if (json is! Map) return null;
    double read(String key) => (json[key] as num?)?.toDouble() ?? 0;
    return ModelMetrics(
      cagr: read('cagr'),
      sharpe: read('sharpe'),
      maxDrawdown: read('maxDrawdown'),
    );
  }
}

class RankingModel {
  const RankingModel({
    required this.id,
    required this.name,
    required this.description,
    required this.primary,
    this.backtest,
    this.test2026,
  });

  final String id;
  final String name;
  final String description;
  final bool primary;
  final ModelMetrics? backtest;
  final ModelMetrics? test2026;

  factory RankingModel.fromJson(Map<String, dynamic> json) {
    final metrics = json['metrics'];
    return RankingModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      primary: json['primary'] == true,
      backtest: ModelMetrics.fromJson(
        metrics is Map ? metrics['backtest'] : null,
      ),
      test2026: ModelMetrics.fromJson(
        metrics is Map ? metrics['test2026'] : null,
      ),
    );
  }
}

class RankingReason {
  const RankingReason({required this.factor, required this.up});

  final String factor;
  final bool up;

  static List<RankingReason> listFrom(Object? json) => [
    for (final item in (json as List?) ?? const [])
      if (item is Map)
        RankingReason(
          factor: item['factor']?.toString() ?? '',
          up: item['effect'] == 'up',
        ),
  ];
}

class RankingPick {
  const RankingPick({
    required this.code,
    this.rank,
    this.name,
    this.price,
    this.changePct,
    this.total,
    this.reasons = const [],
  });

  final String code;

  /// Null khi mã đang theo dõi không đủ thanh khoản để được chấm.
  final int? rank;
  final String? name;

  /// Giá mới nhất, không phải giá ngày xếp hạng.
  final double? price;
  final double? changePct;
  final int? total;
  final List<RankingReason> reasons;

  factory RankingPick.fromJson(Map<String, dynamic> json) => RankingPick(
    code: json['code']?.toString() ?? '',
    rank: (json['rank'] as num?)?.toInt(),
    name: json['name']?.toString(),
    price: (json['price'] as num?)?.toDouble(),
    changePct: (json['changePct'] as num?)?.toDouble(),
    total: (json['total'] as num?)?.toInt(),
    reasons: RankingReason.listFrom(json['reasons']),
  );
}

class RankingPicks {
  const RankingPicks({
    required this.tradingDate,
    required this.bearish,
    required this.picks,
  });

  final String tradingDate;
  final bool bearish;
  final List<RankingPick> picks;

  factory RankingPicks.fromJson(Map<String, dynamic> json) {
    final regime = json['regime'];
    return RankingPicks(
      tradingDate: json['tradingDate']?.toString() ?? '',
      bearish: regime is Map && regime['bearish'] == true,
      picks: [
        for (final item in (json['picks'] as List?) ?? const [])
          if (item is Map)
            RankingPick.fromJson(Map<String, dynamic>.from(item)),
      ],
    );
  }
}

class CurvePoint {
  const CurvePoint(this.equity, this.index);

  final double equity;
  final double index;
}

class JournalEntry {
  const JournalEntry({
    required this.code,
    required this.signalDate,
    required this.live,
    this.returnPct,
    this.indexPct,
  });

  final String code;
  final String signalDate;
  final bool live;
  final double? returnPct;
  final double? indexPct;

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
    code: json['code']?.toString() ?? '',
    signalDate: json['signalDate']?.toString() ?? '',
    live: json['live'] == true,
    returnPct: (json['returnPct'] as num?)?.toDouble(),
    indexPct: (json['indexPct'] as num?)?.toDouble(),
  );
}

class RankingJournal {
  const RankingJournal({
    required this.settled,
    required this.entries,
    this.avgReturnPct,
    this.avgIndexPct,
  });

  final int settled;
  final double? avgReturnPct;
  final double? avgIndexPct;
  final List<JournalEntry> entries;

  factory RankingJournal.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] is Map ? json['summary'] as Map : const {};
    return RankingJournal(
      settled: (summary['settled'] as num?)?.toInt() ?? 0,
      avgReturnPct: (summary['avgReturnPct'] as num?)?.toDouble(),
      avgIndexPct: (summary['avgIndexPct'] as num?)?.toDouble(),
      entries: [
        for (final item in (json['entries'] as List?) ?? const [])
          if (item is Map)
            JournalEntry.fromJson(Map<String, dynamic>.from(item)),
      ],
    );
  }
}

class RankingRepository {
  RankingRepository(this._dio);

  final Dio _dio;

  Future<List<RankingModel>> models() => _run(() async {
    final res = await _dio.get<List<dynamic>>(ApiEndpoints.rankingModels);
    return [
      for (final item in res.data ?? const [])
        if (item is Map) RankingModel.fromJson(Map<String, dynamic>.from(item)),
    ];
  });

  Future<RankingPicks> picks(String modelId) => _run(() async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.rankingPicks(modelId),
    );
    return RankingPicks.fromJson(res.data ?? const {});
  });

  Future<List<CurvePoint>> performance(String modelId) => _run(() async {
    final res = await _dio.get<List<dynamic>>(
      ApiEndpoints.rankingPerformance(modelId),
      queryParameters: {'period': '2026'},
    );
    return [
      for (final item in res.data ?? const [])
        if (item is Map)
          CurvePoint(
            (item['equity'] as num).toDouble(),
            (item['vnindex'] as num).toDouble(),
          ),
    ];
  });

  Future<RankingJournal> journal(String modelId) => _run(() async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.rankingJournal(modelId),
    );
    return RankingJournal.fromJson(res.data ?? const {});
  });

  /// Điểm của các mã trong mọi danh sách theo dõi, mỗi mã một lần.
  Future<List<RankingPick>> watchlistScores(String modelId) => _run(() async {
    final lists = await _dio.get<List<dynamic>>(ApiEndpoints.watchlists);
    final byCode = <String, RankingPick>{};
    for (final list in lists.data ?? const []) {
      if (list is! Map) continue;
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.rankingWatchlist(list['id'].toString()),
        queryParameters: {'modelId': modelId},
      );
      for (final item in (res.data?['items'] as List?) ?? const []) {
        if (item is! Map) continue;
        final quote = ((list['items'] as List?) ?? const [])
            .whereType<Map>()
            .where((i) => i['code'] == item['code'])
            .firstOrNull;
        final pick = RankingPick.fromJson({
          ...Map<String, dynamic>.from(item),
          'name': quote?['name'],
          'price': quote?['close'],
          'changePct': quote?['changePct'],
        });
        byCode[pick.code] = pick;
      }
    }
    return byCode.values.toList()
      ..sort((a, b) => (a.rank ?? 1 << 30).compareTo(b.rank ?? 1 << 30));
  });

  Future<Set<String>> subscriptions() => _run(() async {
    final res = await _dio.get<List<dynamic>>(
      ApiEndpoints.rankingSubscriptions,
    );
    return {for (final id in res.data ?? const []) id.toString()};
  });

  Future<void> setSubscribed(String modelId, bool subscribed) => _run(() async {
    final path = ApiEndpoints.rankingSubscription(modelId);
    if (subscribed) {
      await _dio.put<void>(path);
    } else {
      await _dio.delete<void>(path);
    }
  });

  Future<T> _run<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
