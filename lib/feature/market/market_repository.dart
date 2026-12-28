import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/http/page_result.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:dio/dio.dart';

class BoardRow {
  const BoardRow({
    required this.code,
    required this.name,
    required this.exchange,
    this.open,
    this.high,
    this.low,
    this.close,
    this.volume,
    this.value,
    this.reference,
    this.change,
    this.changePct,
  });

  final String code;
  final String name;
  final String exchange;
  final double? open;
  final double? high;
  final double? low;
  final double? close;
  final int? volume;
  final double? value;
  final double? reference;
  final double? change;
  final double? changePct;

  BoardRow copyWithTick(PriceTick tick) => BoardRow(
    code: code,
    name: name,
    exchange: exchange,
    open: open,
    high: high,
    low: low,
    close: tick.close,
    volume: tick.volume > 0 ? tick.volume : volume,
    value: tick.tradedValue ?? value,
    reference: tick.reference ?? reference,
    change: tick.change ?? change,
    changePct: tick.changePct ?? changePct,
  );

  factory BoardRow.fromJson(Map<String, dynamic> json) => BoardRow(
    code: json['code']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    exchange: json['exchange']?.toString() ?? '',
    open: (json['open'] as num?)?.toDouble(),
    high: (json['high'] as num?)?.toDouble(),
    low: (json['low'] as num?)?.toDouble(),
    close: (json['close'] as num?)?.toDouble(),
    volume: (json['volume'] as num?)?.toInt(),
    value: (json['value'] as num?)?.toDouble(),
    reference: (json['reference'] as num?)?.toDouble(),
    change: (json['change'] as num?)?.toDouble(),
    changePct: (json['changePct'] as num?)?.toDouble(),
  );
}

class BoardPage {
  const BoardPage({this.tradingDate, required this.page});

  final String? tradingDate;
  final PageResult<BoardRow> page;

  factory BoardPage.fromJson(Map<String, dynamic> json) => BoardPage(
    tradingDate: json['tradingDate']?.toString(),
    page: PageResult.fromJson(
      Map<String, dynamic>.from((json['page'] as Map?) ?? const {}),
      BoardRow.fromJson,
    ),
  );
}

class SymbolView {
  const SymbolView({
    required this.code,
    required this.name,
    required this.exchange,
    this.close,
    this.changePct,
  });

  final String code;
  final String name;
  final String exchange;
  final double? close;
  final double? changePct;

  factory SymbolView.fromJson(Map<String, dynamic> json) => SymbolView(
    code: json['code']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    exchange: json['exchange']?.toString() ?? '',
    close: (json['close'] as num?)?.toDouble(),
    changePct: (json['changePct'] as num?)?.toDouble(),
  );
}

class IndexSummary {
  const IndexSummary({
    required this.symbol,
    required this.name,
    this.firstDay,
    this.lastDay,
    required this.points,
    required this.candles,
    this.close,
    this.changePct,
  });

  final String symbol;
  final String name;
  final String? firstDay;
  final String? lastDay;
  final int points;
  final int candles;
  final double? close;
  final double? changePct;

  IndexSummary copyWithTick(PriceTick tick) => IndexSummary(
    symbol: symbol,
    name: name,
    firstDay: firstDay,
    lastDay: lastDay,
    points: points,
    candles: candles,
    close: tick.close,
    changePct: tick.changePct ?? changePct,
  );

  factory IndexSummary.fromJson(Map<String, dynamic> json) => IndexSummary(
    symbol: json['symbol']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    firstDay: json['firstDay']?.toString(),
    lastDay: json['lastDay']?.toString(),
    points: (json['points'] as num?)?.toInt() ?? 0,
    candles: (json['candles'] as num?)?.toInt() ?? 0,
    close: (json['close'] as num?)?.toDouble(),
    changePct: (json['changePct'] as num?)?.toDouble(),
  );
}

class IndexMembers {
  const IndexMembers({
    required this.code,
    required this.label,
    this.observedOn,
    required this.symbols,
  });

  final String code;
  final String label;
  final String? observedOn;
  final List<String> symbols;

  factory IndexMembers.fromJson(Map<String, dynamic> json) => IndexMembers(
    code: json['code']?.toString() ?? '',
    label: json['label']?.toString() ?? '',
    observedOn: json['observedOn']?.toString(),
    symbols: ((json['symbols'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList(),
  );
}

class GroupSummary {
  const GroupSummary({
    required this.slug,
    required this.label,
    required this.kind,
    required this.symbolCount,
    this.source,
    this.sourceName,
    this.observedOn,
  });

  final String slug;
  final String label;
  final String kind;
  final int symbolCount;
  final String? source;
  final String? sourceName;
  final String? observedOn;

  factory GroupSummary.fromJson(Map<String, dynamic> json) => GroupSummary(
    slug: json['slug']?.toString() ?? '',
    label: json['label']?.toString() ?? '',
    kind: json['kind']?.toString() ?? '',
    symbolCount: (json['symbolCount'] as num?)?.toInt() ?? 0,
    source: json['source']?.toString(),
    sourceName: json['sourceName']?.toString(),
    observedOn: json['observedOn']?.toString(),
  );
}

class GroupMembers {
  const GroupMembers({
    required this.code,
    required this.label,
    this.observedOn,
    required this.symbols,
    this.kind,
    this.source,
    this.sourceName,
  });

  final String code;
  final String label;
  final String? observedOn;
  final List<String> symbols;
  final String? kind;

  /// Đường dẫn bài gốc và tên nơi phát hành; tên chỉ có ở chủ đề.
  final String? source;
  final String? sourceName;

  bool get isTheme => kind == 'THEME';

  factory GroupMembers.fromJson(Map<String, dynamic> json) => GroupMembers(
    code: json['code']?.toString() ?? '',
    label: json['label']?.toString() ?? '',
    observedOn: json['observedOn']?.toString(),
    symbols: ((json['symbols'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList(),
    kind: json['kind']?.toString(),
    source: json['source']?.toString(),
    sourceName: json['sourceName']?.toString(),
  );
}

class ScreenerRow {
  const ScreenerRow({
    required this.code,
    required this.name,
    required this.exchange,
    required this.close,
    this.reference,
    this.change,
    this.changePct,
    required this.volume,
    this.tradedValue,
    this.rsi14,
  });

  final String code;
  final String name;
  final String exchange;
  final double close;
  final double? reference;
  final double? change;
  final double? changePct;
  final int volume;
  final double? tradedValue;
  final double? rsi14;

  ScreenerRow copyWithTick(PriceTick tick) => ScreenerRow(
    code: code,
    name: name,
    exchange: exchange,
    close: tick.close,
    reference: tick.reference ?? reference,
    change: tick.change ?? change,
    changePct: tick.changePct ?? changePct,
    volume: tick.volume > 0 ? tick.volume : volume,
    tradedValue: tick.tradedValue ?? tradedValue,
    rsi14: rsi14,
  );

  factory ScreenerRow.fromJson(Map<String, dynamic> json) => ScreenerRow(
    code: json['code']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    exchange: json['exchange']?.toString() ?? '',
    close: (json['close'] as num?)?.toDouble() ?? 0,
    reference: (json['reference'] as num?)?.toDouble(),
    change: (json['change'] as num?)?.toDouble(),
    changePct: (json['changePct'] as num?)?.toDouble(),
    volume: (json['volume'] as num?)?.toInt() ?? 0,
    tradedValue: (json['tradedValue'] as num?)?.toDouble(),
    rsi14: (json['rsi14'] as num?)?.toDouble(),
  );
}

class ScreenerPage {
  const ScreenerPage({this.tradingDate, required this.page});

  final String? tradingDate;
  final PageResult<ScreenerRow> page;

  factory ScreenerPage.fromJson(Map<String, dynamic> json) => ScreenerPage(
    tradingDate: json['tradingDate']?.toString(),
    page: PageResult.fromJson(
      Map<String, dynamic>.from((json['page'] as Map?) ?? const {}),
      ScreenerRow.fromJson,
    ),
  );
}

class CandlePoint {
  const CandlePoint({required this.date, this.close, this.volume});

  final DateTime date;
  final double? close;
  final int? volume;

  factory CandlePoint.fromJson(Map<String, dynamic> json) => CandlePoint(
    date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
    close: (json['close'] as num?)?.toDouble(),
    volume: (json['volume'] as num?)?.toInt(),
  );
}

class ScreenerCriteria {
  const ScreenerCriteria({
    this.exchange,
    this.group,
    this.minClose,
    this.maxClose,
    this.minChangePct,
    this.maxChangePct,
    this.minVolume,
    this.minValue,
    this.minRsi,
    this.maxRsi,
    this.sort = 'value',
    this.order = 'desc',
    this.page = 0,
    this.size = 50,
  });

  final String? exchange;
  final String? group;
  final double? minClose;
  final double? maxClose;
  final double? minChangePct;
  final double? maxChangePct;
  final int? minVolume;
  final double? minValue;
  final double? minRsi;
  final double? maxRsi;
  final String sort;
  final String order;
  final int page;
  final int size;

  Map<String, dynamic> toQuery() => {
    if (exchange != null && exchange!.isNotEmpty) 'exchange': exchange,
    if (group != null && group!.isNotEmpty) 'group': group,
    if (minClose != null) 'minClose': minClose,
    if (maxClose != null) 'maxClose': maxClose,
    if (minChangePct != null) 'minChangePct': minChangePct,
    if (maxChangePct != null) 'maxChangePct': maxChangePct,
    if (minVolume != null) 'minVolume': minVolume,
    if (minValue != null) 'minValue': minValue,
    if (minRsi != null) 'minRsi': minRsi,
    if (maxRsi != null) 'maxRsi': maxRsi,
    'sort': sort,
    'order': order,
    'page': page,
    'size': size,
  };
}

class MarketRepository {
  MarketRepository(this._dio);

  final Dio _dio;

  Future<BoardPage> fetchBoard({
    String? exchange,
    String? index,
    String? group,
    String q = '',
    String sort = 'value',
    String order = 'desc',
    int page = 0,
    int size = 50,
    String? date,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.board,
        queryParameters: {
          if (exchange != null && exchange.isNotEmpty) 'exchange': exchange,
          if (index != null && index.isNotEmpty) 'index': index,
          if (group != null && group.isNotEmpty) 'group': group,
          if (q.isNotEmpty) 'q': q,
          'date': ?date,
          'sort': sort,
          'order': order,
          'page': page,
          'size': size,
        },
      );
      return BoardPage.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<SymbolView>> searchSymbols(String q, {int limit = 30}) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        ApiEndpoints.symbols,
        queryParameters: {'q': q, 'limit': limit},
      );
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => SymbolView.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<IndexSummary>> fetchIndexes() async {
    try {
      final res = await _dio.get<List<dynamic>>(ApiEndpoints.indexes);
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => IndexSummary.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<IndexMembers>> fetchIndexMembers(String code) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        ApiEndpoints.indexMembers(code),
      );
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => IndexMembers.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<CandlePoint>> fetchCandles(String code, {String? to}) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        ApiEndpoints.stockCandles(code),
        queryParameters: {'to': ?to},
      );
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => CandlePoint.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<GroupSummary>> fetchGroups({String q = ''}) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        ApiEndpoints.groups,
        queryParameters: {if (q.isNotEmpty) 'q': q},
      );
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => GroupSummary.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Tạo chủ đề mới, hoặc sửa chủ đề [slug].
  Future<void> saveTheme({
    String? slug,
    required String label,
    required List<String> symbols,
    required String source,
    required String sourceName,
  }) async {
    final data = {
      'label': label,
      'symbols': symbols,
      'source': source,
      'sourceName': sourceName,
    };
    try {
      if (slug == null) {
        await _dio.post<void>(ApiEndpoints.adminThemes, data: data);
      } else {
        await _dio.put<void>(ApiEndpoints.adminTheme(slug), data: data);
      }
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> deleteTheme(String slug) async {
    try {
      await _dio.delete<void>(ApiEndpoints.adminTheme(slug));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<GroupMembers> fetchGroupSymbols(String slug) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.groupSymbols(slug),
      );
      return GroupMembers.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<GroupMembers>> fetchIndustryClassification({
    String code = '',
  }) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        ApiEndpoints.industryClassification,
        queryParameters: {if (code.isNotEmpty) 'code': code},
      );
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => GroupMembers.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<ScreenerPage> fetchScreener(ScreenerCriteria criteria) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.screener,
        queryParameters: criteria.toQuery(),
      );
      return ScreenerPage.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<PriceTick>> fetchSnapshot(List<String> symbols) async {
    if (symbols.isEmpty) return const [];
    try {
      final res = await _dio.get<List<dynamic>>(
        ApiEndpoints.realtimeSnapshot,
        queryParameters: {'symbols': symbols.take(50).join(',')},
      );
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => PriceTick.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
