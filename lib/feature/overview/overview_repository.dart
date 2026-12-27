import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:dio/dio.dart';

class IndexQuote {
  const IndexQuote({
    required this.code,
    required this.label,
    this.tradingDate,
    required this.close,
    this.prevClose,
    this.change,
    this.changePct,
    this.volume,
    this.tradedValue,
  });

  final String code;
  final String label;
  final String? tradingDate;
  final double close;
  final double? prevClose;
  final double? change;
  final double? changePct;
  final int? volume;
  final double? tradedValue;

  IndexQuote copyWithTick(PriceTick tick) => IndexQuote(
    code: code,
    label: label,
    tradingDate: tick.tradingDate ?? tradingDate,
    close: tick.close,
    prevClose: tick.reference ?? prevClose,
    change: tick.change ?? change,
    changePct: tick.changePct ?? changePct,
    volume: tick.volume > 0 ? tick.volume : volume,
    tradedValue: tick.tradedValue ?? tradedValue,
  );

  factory IndexQuote.fromJson(Map<String, dynamic> json) => IndexQuote(
    code: json['code']?.toString() ?? '',
    label: json['label']?.toString() ?? json['code']?.toString() ?? '',
    tradingDate: json['tradingDate']?.toString(),
    close: (json['close'] as num?)?.toDouble() ?? 0,
    prevClose: (json['prevClose'] as num?)?.toDouble(),
    change: (json['change'] as num?)?.toDouble(),
    changePct: (json['changePct'] as num?)?.toDouble(),
    volume: (json['volume'] as num?)?.toInt(),
    tradedValue: (json['tradedValue'] as num?)?.toDouble(),
  );
}

class ExchangeBreadth {
  const ExchangeBreadth({
    required this.exchange,
    required this.listedSymbols,
    required this.tradedSymbols,
    required this.advancing,
    required this.declining,
    required this.unchanged,
    required this.noReference,
    required this.sessionCoveredSymbols,
    this.ceiling,
    this.floor,
  });

  final String exchange;
  final int listedSymbols;
  final int tradedSymbols;
  final int advancing;
  final int declining;
  final int unchanged;
  final int noReference;
  final int sessionCoveredSymbols;
  final int? ceiling;
  final int? floor;

  factory ExchangeBreadth.fromJson(Map<String, dynamic> json) =>
      ExchangeBreadth(
        exchange: json['exchange']?.toString() ?? '',
        listedSymbols: (json['listedSymbols'] as num?)?.toInt() ?? 0,
        tradedSymbols: (json['tradedSymbols'] as num?)?.toInt() ?? 0,
        advancing: (json['advancing'] as num?)?.toInt() ?? 0,
        declining: (json['declining'] as num?)?.toInt() ?? 0,
        unchanged: (json['unchanged'] as num?)?.toInt() ?? 0,
        noReference: (json['noReference'] as num?)?.toInt() ?? 0,
        sessionCoveredSymbols:
            (json['sessionCoveredSymbols'] as num?)?.toInt() ?? 0,
        ceiling: (json['ceiling'] as num?)?.toInt(),
        floor: (json['floor'] as num?)?.toInt(),
      );
}

class MarketBreadth {
  const MarketBreadth({required this.overall, required this.exchanges});

  final ExchangeBreadth overall;
  final List<ExchangeBreadth> exchanges;

  factory MarketBreadth.fromJson(Map<String, dynamic> json) => MarketBreadth(
    overall: ExchangeBreadth.fromJson(
      Map<String, dynamic>.from((json['overall'] as Map?) ?? const {}),
    ),
    exchanges: ((json['exchanges'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => ExchangeBreadth.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
}

class MarketLiquidity {
  const MarketLiquidity({required this.totalVolume, required this.totalValue});

  final int totalVolume;
  final double totalValue;

  factory MarketLiquidity.fromJson(Map<String, dynamic> json) =>
      MarketLiquidity(
        totalVolume: (json['totalVolume'] as num?)?.toInt() ?? 0,
        totalValue: (json['totalValue'] as num?)?.toDouble() ?? 0,
      );
}

class ForeignFlow {
  const ForeignFlow({
    required this.coveredSymbols,
    required this.tradedSymbols,
    required this.coverageRatio,
    this.buyVolume,
    this.sellVolume,
    this.netVolume,
  });

  final int coveredSymbols;
  final int tradedSymbols;
  final double coverageRatio;
  final int? buyVolume;
  final int? sellVolume;
  final int? netVolume;

  factory ForeignFlow.fromJson(Map<String, dynamic> json) => ForeignFlow(
    coveredSymbols: (json['coveredSymbols'] as num?)?.toInt() ?? 0,
    tradedSymbols: (json['tradedSymbols'] as num?)?.toInt() ?? 0,
    coverageRatio: (json['coverageRatio'] as num?)?.toDouble() ?? 0,
    buyVolume: (json['buyVolume'] as num?)?.toInt(),
    sellVolume: (json['sellVolume'] as num?)?.toInt(),
    netVolume: (json['netVolume'] as num?)?.toInt(),
  );
}

class TopMover {
  const TopMover({
    required this.code,
    required this.name,
    required this.exchange,
    required this.close,
    this.reference,
    this.change,
    this.changePct,
    required this.volume,
    this.tradedValue,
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

  TopMover copyWithTick(PriceTick tick) => TopMover(
    code: code,
    name: name,
    exchange: exchange,
    close: tick.close,
    reference: tick.reference ?? reference,
    change: tick.change ?? change,
    changePct: tick.changePct ?? changePct,
    volume: tick.volume > 0 ? tick.volume : volume,
    tradedValue: tick.tradedValue ?? tradedValue,
  );

  factory TopMover.fromJson(Map<String, dynamic> json) => TopMover(
    code: json['code']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    exchange: json['exchange']?.toString() ?? '',
    close: (json['close'] as num?)?.toDouble() ?? 0,
    reference: (json['reference'] as num?)?.toDouble(),
    change: (json['change'] as num?)?.toDouble(),
    changePct: (json['changePct'] as num?)?.toDouble(),
    volume: (json['volume'] as num?)?.toInt() ?? 0,
    tradedValue: (json['tradedValue'] as num?)?.toDouble(),
  );
}

class MarketOverview {
  const MarketOverview({
    this.tradingDate,
    required this.indices,
    required this.marketBreadth,
    required this.liquidity,
    required this.foreignFlow,
    required this.topGainers,
    required this.topLosers,
    required this.mostActiveByValue,
  });

  final String? tradingDate;
  final List<IndexQuote> indices;
  final MarketBreadth marketBreadth;
  final MarketLiquidity liquidity;
  final ForeignFlow foreignFlow;
  final List<TopMover> topGainers;
  final List<TopMover> topLosers;
  final List<TopMover> mostActiveByValue;

  /// Mã cần nghe giá: các chỉ số và mã trong ba danh sách.
  Set<String> get liveCodes => {
    for (final i in indices) i.code,
    for (final m in [...topGainers, ...topLosers, ...mostActiveByValue]) m.code,
  };

  /// Cập nhật giá theo tick. Thứ hạng giữ nguyên như lần tải gần nhất.
  MarketOverview applyTick(PriceTick tick) {
    List<TopMover> movers(List<TopMover> list) => [
      for (final m in list) m.code == tick.code ? m.copyWithTick(tick) : m,
    ];
    return MarketOverview(
      tradingDate: tradingDate,
      indices: [
        for (final i in indices) i.code == tick.code ? i.copyWithTick(tick) : i,
      ],
      marketBreadth: marketBreadth,
      liquidity: liquidity,
      foreignFlow: foreignFlow,
      topGainers: movers(topGainers),
      topLosers: movers(topLosers),
      mostActiveByValue: movers(mostActiveByValue),
    );
  }

  factory MarketOverview.fromJson(Map<String, dynamic> json) => MarketOverview(
    tradingDate: json['tradingDate']?.toString(),
    indices: ((json['indices'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => IndexQuote.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    marketBreadth: MarketBreadth.fromJson(
      Map<String, dynamic>.from((json['marketBreadth'] as Map?) ?? const {}),
    ),
    liquidity: MarketLiquidity.fromJson(
      Map<String, dynamic>.from((json['liquidity'] as Map?) ?? const {}),
    ),
    foreignFlow: ForeignFlow.fromJson(
      Map<String, dynamic>.from((json['foreignFlow'] as Map?) ?? const {}),
    ),
    topGainers: ((json['topGainers'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => TopMover.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    topLosers: ((json['topLosers'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => TopMover.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    mostActiveByValue: ((json['mostActiveByValue'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => TopMover.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
}

class LeaderStock {
  const LeaderStock({
    required this.code,
    this.close,
    this.changePct,
    this.volume,
  });

  final String code;
  final double? close;
  final double? changePct;
  final int? volume;

  factory LeaderStock.fromJson(Map<String, dynamic> json) => LeaderStock(
    code: json['code']?.toString() ?? '',
    close: (json['close'] as num?)?.toDouble(),
    changePct: (json['changePct'] as num?)?.toDouble(),
    volume: (json['volume'] as num?)?.toInt(),
  );
}

class IndustryPerformance {
  const IndustryPerformance({
    required this.slug,
    required this.label,
    required this.kind,
    required this.totalSymbols,
    required this.tradedSymbols,
    required this.advancing,
    required this.declining,
    required this.unchanged,
    required this.totalVolume,
    required this.totalValue,
    this.avgChangePct,
    this.valueWeightedChangePct,
    this.topGainer,
    this.mostActive,
  });

  final String slug;
  final String label;
  final String kind;
  final int totalSymbols;
  final int tradedSymbols;
  final int advancing;
  final int declining;
  final int unchanged;
  final int totalVolume;
  final double totalValue;
  final double? avgChangePct;
  final double? valueWeightedChangePct;
  final LeaderStock? topGainer;
  final LeaderStock? mostActive;

  factory IndustryPerformance.fromJson(Map<String, dynamic> json) =>
      IndustryPerformance(
        slug: json['slug']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
        kind: json['kind']?.toString() ?? '',
        totalSymbols: (json['totalSymbols'] as num?)?.toInt() ?? 0,
        tradedSymbols: (json['tradedSymbols'] as num?)?.toInt() ?? 0,
        advancing: (json['advancing'] as num?)?.toInt() ?? 0,
        declining: (json['declining'] as num?)?.toInt() ?? 0,
        unchanged: (json['unchanged'] as num?)?.toInt() ?? 0,
        totalVolume: (json['totalVolume'] as num?)?.toInt() ?? 0,
        totalValue: (json['totalValue'] as num?)?.toDouble() ?? 0,
        avgChangePct: (json['avgChangePct'] as num?)?.toDouble(),
        valueWeightedChangePct: (json['valueWeightedChangePct'] as num?)
            ?.toDouble(),
        topGainer: json['topGainer'] is Map
            ? LeaderStock.fromJson(
                Map<String, dynamic>.from(json['topGainer'] as Map),
              )
            : null,
        mostActive: json['mostActive'] is Map
            ? LeaderStock.fromJson(
                Map<String, dynamic>.from(json['mostActive'] as Map),
              )
            : null,
      );
}

class IndustryOverview {
  const IndustryOverview({this.tradingDate, required this.items});

  final String? tradingDate;
  final List<IndustryPerformance> items;

  factory IndustryOverview.fromJson(Map<String, dynamic> json) =>
      IndustryOverview(
        tradingDate: json['tradingDate']?.toString(),
        items: ((json['items'] as List?) ?? const [])
            .whereType<Map>()
            .map(
              (e) => IndustryPerformance.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList(),
      );
}

class HeatmapStock {
  const HeatmapStock({
    required this.code,
    required this.name,
    required this.exchange,
    required this.close,
    this.changePct,
    required this.volume,
    required this.tradedValue,
    this.marketCap,
    required this.weight,
    required this.colorBucket,
  });

  final String code;
  final String name;
  final String exchange;
  final double close;
  final double? changePct;
  final int volume;
  final double tradedValue;
  final double? marketCap;
  final double weight;
  final String colorBucket;

  factory HeatmapStock.fromJson(Map<String, dynamic> json) => HeatmapStock(
    code: json['code']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    exchange: json['exchange']?.toString() ?? '',
    close: (json['close'] as num?)?.toDouble() ?? 0,
    changePct: (json['changePct'] as num?)?.toDouble(),
    volume: (json['volume'] as num?)?.toInt() ?? 0,
    tradedValue: (json['tradedValue'] as num?)?.toDouble() ?? 0,
    marketCap: (json['marketCap'] as num?)?.toDouble(),
    weight: (json['weight'] as num?)?.toDouble() ?? 0,
    colorBucket: json['colorBucket']?.toString() ?? 'REF',
  );
}

class HeatmapGroup {
  const HeatmapGroup({
    required this.slug,
    required this.label,
    required this.kind,
    required this.totalWeight,
    this.changePct,
    required this.advancing,
    required this.declining,
    required this.unchanged,
    required this.stocks,
  });

  final String slug;
  final String label;
  final String kind;
  final double totalWeight;
  final double? changePct;
  final int advancing;
  final int declining;
  final int unchanged;
  final List<HeatmapStock> stocks;

  factory HeatmapGroup.fromJson(Map<String, dynamic> json) => HeatmapGroup(
    slug: json['slug']?.toString() ?? '',
    label: json['label']?.toString() ?? '',
    kind: json['kind']?.toString() ?? '',
    totalWeight: (json['totalWeight'] as num?)?.toDouble() ?? 0,
    changePct: (json['changePct'] as num?)?.toDouble(),
    advancing: (json['advancing'] as num?)?.toInt() ?? 0,
    declining: (json['declining'] as num?)?.toInt() ?? 0,
    unchanged: (json['unchanged'] as num?)?.toInt() ?? 0,
    stocks: ((json['stocks'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => HeatmapStock.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
}

class HeatmapData {
  const HeatmapData({
    this.tradingDate,
    required this.kind,
    required this.metric,
    required this.groups,
  });

  final String? tradingDate;
  final String kind;
  final String metric;
  final List<HeatmapGroup> groups;

  factory HeatmapData.fromJson(Map<String, dynamic> json) => HeatmapData(
    tradingDate: json['tradingDate']?.toString(),
    kind: json['kind']?.toString() ?? 'INDUSTRY',
    metric: json['metric']?.toString() ?? 'tradedValue',
    groups: ((json['groups'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => HeatmapGroup.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
}

class NewsItem {
  const NewsItem({
    required this.title,
    required this.link,
    this.published,
    this.summary,
    this.sentiment,
    this.symbols = const [],
  });

  final String title;
  final String link;
  final DateTime? published;

  /// Null khi máy chủ chưa phân tích tin này.
  final String? summary;
  final String? sentiment;
  final List<({String symbol, String sentiment})> symbols;

  factory NewsItem.fromJson(Map<String, dynamic> json) => NewsItem(
    title: json['title']?.toString() ?? '',
    link: json['link']?.toString() ?? '',
    published: json['published'] is String
        ? DateTime.tryParse(json['published'] as String)
        : null,
    summary: json['summary']?.toString(),
    sentiment: json['sentiment']?.toString(),
    symbols: [
      for (final s in json['symbols'] as List? ?? const [])
        if (s is Map)
          (
            symbol: s['symbol']?.toString() ?? '',
            sentiment: s['sentiment']?.toString() ?? 'NEUTRAL',
          ),
    ],
  );
}

class ArticleBlock {
  const ArticleBlock({required this.type, required this.text, this.url});

  final String type;
  final String text;
  final String? url;
}

class Article {
  const Article({
    required this.title,
    required this.description,
    required this.source,
    required this.blocks,
  });

  final String title;
  final String description;
  final String source;
  final List<ArticleBlock> blocks;

  factory Article.fromJson(Map<String, dynamic> json) => Article(
    title: json['title']?.toString() ?? '',
    description: json['description']?.toString() ?? '',
    source: json['source']?.toString() ?? '',
    blocks: [
      for (final b in json['blocks'] as List? ?? const [])
        if (b is Map)
          ArticleBlock(
            type: b['type']?.toString() ?? 'paragraph',
            text: b['text']?.toString() ?? '',
            url: b['url']?.toString(),
          ),
    ],
  );
}

class CalendarEvent {
  const CalendarEvent({
    this.releaseDate,
    required this.title,
    required this.source,
  });

  final String? releaseDate;
  final String title;
  final String source;

  factory CalendarEvent.fromJson(Map<String, dynamic> json) => CalendarEvent(
    releaseDate: json['releaseDate']?.toString(),
    title: json['title']?.toString() ?? '',
    source: json['source']?.toString() ?? '',
  );
}

/// Danh sách số liệu công bố trong một ngày của lịch.
class CalendarDetail {
  const CalendarDetail({required this.items});

  final List<String> items;

  factory CalendarDetail.fromJson(Map<String, dynamic> json) => CalendarDetail(
    items: (json['items'] as List? ?? const []).map((e) => '$e').toList(),
  );
}

class OverviewRepository {
  OverviewRepository(this._dio);

  final Dio _dio;

  Future<MarketOverview> fetchMarketOverview({
    String? date,
    int topLimit = 5,
    int minVolume = 100000,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.marketOverview,
        queryParameters: {
          'date': ?date,
          'topLimit': topLimit,
          'minVolume': minVolume,
        },
      );
      return MarketOverview.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<IndustryOverview> fetchIndustryOverview({
    String? date,
    String? kind,
    String sort = 'avgChangePct',
    String order = 'desc',
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.industryOverview,
        queryParameters: {
          'date': ?date,
          if (kind != null && kind.isNotEmpty) 'kind': kind,
          'sort': sort,
          'order': order,
        },
      );
      return IndustryOverview.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<HeatmapData> fetchHeatmap({
    String? date,
    String kind = 'INDUSTRY',
    String metric = 'tradedValue',
    int maxStocksPerGroup = 15,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.heatmap,
        queryParameters: {
          'date': ?date,
          'kind': kind,
          'metric': metric,
          'maxStocksPerGroup': maxStocksPerGroup,
        },
      );
      return HeatmapData.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Article> fetchArticle(String link) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.article,
        queryParameters: {'link': link},
      );
      return Article.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<NewsItem>> fetchNews({int limit = 20, int page = 0}) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        ApiEndpoints.news,
        queryParameters: {'limit': limit, 'page': page},
      );
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => NewsItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<NewsItem>> fetchNewsOf(String code) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        ApiEndpoints.stockNews(code.toUpperCase()),
        queryParameters: {'limit': 5},
      );
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => NewsItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<CalendarDetail> fetchCalendarDetail(String date) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.calendarDetail(date),
        // Lần đầu máy chủ phải tải và tách cả file lịch năm.
        options: Options(receiveTimeout: const Duration(seconds: 100)),
      );
      return CalendarDetail.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<CalendarEvent>> fetchCalendar() async {
    try {
      final res = await _dio.get<List<dynamic>>(ApiEndpoints.calendar);
      return (res.data ?? const [])
          .whereType<Map>()
          .map((e) => CalendarEvent.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
