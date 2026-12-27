import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:dio/dio.dart';

double? _double(Object? v) => (v as num?)?.toDouble();
int? _int(Object? v) => (v as num?)?.toInt();

/// Số liệu gốc của một mã mà trợ lý đã dùng.
class SymbolFacts {
  SymbolFacts.fromJson(Map<String, dynamic> json)
    : symbol = json['symbol']?.toString() ?? '',
      priceDate = json['priceDate']?.toString(),
      close = _double(json['close']),
      changePct = _double(json['changePct']),
      pe = _double(json['pe']),
      pb = _double(json['pb']),
      roePct = _double(json['roePct']),
      rsi = _double(json['rsi']),
      rank = _int(json['rank']),
      rankTotal = _int(json['rankTotal']);

  final String symbol;
  final String? priceDate;
  final double? close;
  final double? changePct;
  final double? pe;
  final double? pb;
  final double? roePct;
  final double? rsi;
  final int? rank;
  final int? rankTotal;
}

class MarketFacts {
  MarketFacts.fromJson(Map<String, dynamic> json)
    : tradingDate = json['tradingDate']?.toString(),
      vnindex = _double(json['vnindex']),
      changePct = _double(json['changePct']),
      advancing = _int(json['advancing']) ?? 0,
      declining = _int(json['declining']) ?? 0,
      unchanged = _int(json['unchanged']) ?? 0;

  final String? tradingDate;
  final double? vnindex;
  final double? changePct;
  final int advancing;
  final int declining;
  final int unchanged;
}

class PortfolioFacts {
  PortfolioFacts.fromJson(Map<String, dynamic> json)
    : marketValue = _double(json['marketValue']),
      pnl = _double(json['pnl']);

  final double? marketValue;
  final double? pnl;
}

/// Kết quả tra kho; ô là chữ, số hoặc null.
class ResultTable {
  ResultTable.fromJson(Map<String, dynamic> json)
    : title = json['title']?.toString() ?? '',
      columns = [
        for (final c in json['columns'] as List? ?? const []) c.toString(),
      ],
      rows = [
        for (final r in json['rows'] as List? ?? const [])
          if (r is List) List<Object?>.from(r),
      ],
      truncated = json['truncated'] == true,
      mixedPeriods = json['mixedPeriods'] == true,
      sql = json['sql']?.toString() ?? '';

  final String title;
  final List<String> columns;
  final List<List<Object?>> rows;
  final bool truncated;
  final bool mixedPeriods;
  final String sql;
}

enum StudyVerdict { tooFew, noClearEdge, better, worse }

/// Phép thử một điều kiện mua trên quá khứ. [symbols] rỗng là cả thị trường.
class SignalStudy {
  factory SignalStudy.fromJson(Map<String, dynamic> json) {
    final result = json['result'];
    return SignalStudy._(
      json,
      result is Map ? Map<String, dynamic>.from(result) : const {},
    );
  }

  SignalStudy._(Map<String, dynamic> json, Map<String, dynamic> result)
    : title = json['title']?.toString() ?? '',
      symbols = [
        for (final s in json['symbols'] as List? ?? const []) s.toString(),
      ],
      conditions = [
        for (final c in json['conditions'] as List? ?? const []) c.toString(),
      ],
      holdSessions = _int(json['holdSessions']) ?? 0,
      trades = _int(result['trades']) ?? 0,
      avgPct = _double(result['avgPct']),
      avgAfterCostPct = _double(result['avgAfterCostPct']),
      winRatePct = _double(result['winRatePct']),
      bestPct = _double(result['bestPct']),
      worstPct = _double(result['worstPct']),
      baselineAvgPct = _double(result['baselineAvgPct']),
      baselineWinRatePct = _double(result['baselineWinRatePct']),
      indexAvgPct = _double(result['indexAvgPct']),
      verdict = switch (result['verdict']) {
        'BETTER' => StudyVerdict.better,
        'WORSE' => StudyVerdict.worse,
        'NO_CLEAR_EDGE' => StudyVerdict.noClearEdge,
        _ => StudyVerdict.tooFew,
      },
      years = [
        for (final y in result['years'] as List? ?? const [])
          if (y is Map)
            (
              year: _int(y['year']) ?? 0,
              trades: _int(y['trades']) ?? 0,
              avgPct: _double(y['avgPct']),
            ),
      ];

  final String title;
  final List<String> symbols;
  final List<String> conditions;
  final int holdSessions;
  final int trades;
  final double? avgPct;
  final double? avgAfterCostPct;
  final double? winRatePct;
  final double? bestPct;
  final double? worstPct;
  final double? baselineAvgPct;
  final double? baselineWinRatePct;
  final double? indexAvgPct;
  final StudyVerdict verdict;
  final List<({int year, int trades, double? avgPct})> years;
}

class MonthStats {
  MonthStats.fromJson(Map<String, dynamic> json)
    : symbol = json['symbol']?.toString() ?? '',
      months = [
        for (final m in json['months'] as List? ?? const [])
          if (m is Map)
            (
              month: _int(m['month']) ?? 0,
              years: _int(m['years']) ?? 0,
              up: _int(m['up']) ?? 0,
              avgPct: _double(m['avgPct']),
            ),
      ];

  final String symbol;
  final List<({int month, int years, int up, double? avgPct})> months;
}

class AssistantAnswer {
  AssistantAnswer.fromJson(Map<String, dynamic> json)
    : answer = json['answer']?.toString() ?? '',
      symbols = [
        for (final e in json['symbols'] as List? ?? const [])
          if (e is Map) SymbolFacts.fromJson(Map<String, dynamic>.from(e)),
      ],
      market = _object(json['market'], MarketFacts.fromJson),
      portfolio = _object(json['portfolio'], PortfolioFacts.fromJson),
      table = _object(json['table'], ResultTable.fromJson),
      study = _object(json['study'], SignalStudy.fromJson),
      months = _object(json['months'], MonthStats.fromJson),
      remaining = _int(json['remaining']) ?? 0;

  final String answer;
  final List<SymbolFacts> symbols;
  final MarketFacts? market;
  final PortfolioFacts? portfolio;
  final ResultTable? table;
  final SignalStudy? study;
  final MonthStats? months;
  final int remaining;
}

T? _object<T>(Object? json, T Function(Map<String, dynamic>) parse) =>
    json is Map ? parse(Map<String, dynamic>.from(json)) : null;

typedef AssistantTurn = ({String question, String answer});

class AssistantRepository {
  AssistantRepository(this._dio);

  final Dio _dio;

  /// [symbol] là mã của trang vừa mở; [history] là các lượt trước.
  Future<AssistantAnswer> ask(
    String question, {
    String? symbol,
    List<AssistantTurn> history = const [],
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.assistantAsk,
        data: {
          'question': question,
          'symbol': ?symbol,
          'history': [
            for (final turn in history)
              {'question': turn.question, 'answer': turn.answer},
          ],
        },
        // Máy chủ có thể chờ hạn mức của mô hình rồi mới trả lời.
        options: Options(receiveTimeout: const Duration(seconds: 90)),
      );
      return AssistantAnswer.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
