import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

enum SyncJobType {
  symbols('SYMBOLS', 'Danh sách mã', 'Mã và sàn giao dịch'),
  dailyOhlc('DAILY_OHLC', 'Giá theo ngày', 'Giá mở, cao, thấp, đóng cửa'),
  minuteOhlc('MINUTE_OHLC', 'Nến một phút', 'Nến 1 phút trong phiên'),
  minutes('MINUTES', 'Dữ liệu phút', 'Khớp lệnh chi tiết theo phút'),
  sessions('SESSIONS', 'Phiên giao dịch', 'Thống kê phiên & tham chiếu'),
  indexes('INDEXES', 'Chỉ số', 'Danh mục chỉ số thị trường'),
  indexCloses('INDEX_CLOSES', 'Đóng cửa chỉ số', 'Điểm đóng cửa các chỉ số'),
  members('MEMBERS', 'Rổ chỉ số', 'Thành phần rổ VN30, HNX30...'),
  industries('INDUSTRIES', 'Phân ngành', 'Cây phân ngành ICB'),
  shares('SHARES', 'Cổ phiếu lưu hành', 'SLCP lưu hành & niêm yết'),
  companies('COMPANIES', 'Doanh nghiệp', 'Hồ sơ doanh nghiệp'),
  news('NEWS', 'Tin tức', 'Tin tức thị trường'),
  calendar('CALENDAR', 'Lịch sự kiện', 'Cổ tức, chốt quyền, ĐHCĐ');

  const SyncJobType(this.code, this.label, this.description);

  final String code;
  final String label;
  final String description;

  static SyncJobType? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final job in values) {
      if (job.code == raw) return job;
    }
    return null;
  }

  static const clusterEod = ['DAILY_OHLC', 'INDEX_CLOSES', 'SESSIONS'];
  static const clusterMinutes = ['MINUTE_OHLC', 'MINUTES'];
  static const clusterReference = [
    'SYMBOLS',
    'INDEXES',
    'MEMBERS',
    'INDUSTRIES',
    'SHARES',
    'COMPANIES',
    'CALENDAR',
  ];
  static const clusterNews = ['NEWS'];
}

class SyncRun extends Equatable {
  const SyncRun({
    required this.id,
    required this.job,
    required this.status,
    this.triggerType,
    this.fromDate,
    this.toDate,
    this.rowsAffected = 0,
    this.errorMessage,
    this.startedAt,
    this.finishedAt,
  });

  final String id;
  final String job;
  final String status;
  final String? triggerType;
  final String? fromDate;
  final String? toDate;
  final int rowsAffected;
  final String? errorMessage;
  final DateTime? startedAt;
  final DateTime? finishedAt;

  factory SyncRun.fromJson(Map<String, dynamic> json) {
    return SyncRun(
      id: json['id']?.toString() ?? '',
      job: json['job']?.toString() ?? '',
      status: json['status']?.toString() ?? 'UNKNOWN',
      triggerType: json['triggerType']?.toString(),
      fromDate: json['fromDate']?.toString(),
      toDate: json['toDate']?.toString(),
      rowsAffected: (json['rowsAffected'] as num?)?.toInt() ?? 0,
      errorMessage: json['errorMessage']?.toString(),
      startedAt: _parseDateTime(json['startedAt']),
      finishedAt: _parseDateTime(json['finishedAt']),
    );
  }

  static DateTime? _parseDateTime(Object? raw) {
    if (raw == null) return null;
    if (raw is String && raw.isNotEmpty) return DateTime.tryParse(raw);
    return null;
  }

  @override
  List<Object?> get props => [
    id,
    job,
    status,
    triggerType,
    fromDate,
    toDate,
    rowsAffected,
    errorMessage,
    startedAt,
    finishedAt,
  ];
}

class SyncStatus extends Equatable {
  const SyncStatus({
    required this.running,
    this.currentJob,
    this.stopRequested = false,
    this.latestDailyOhlcDate,
    this.latestIndexDate,
    this.latestSessionDate,
    this.latestShareReportDate,
    this.symbolCount = 0,
    this.latestRuns = const {},
  });

  final bool running;
  final String? currentJob;
  final bool stopRequested;
  final String? latestDailyOhlcDate;
  final String? latestIndexDate;
  final String? latestSessionDate;
  final String? latestShareReportDate;
  final int symbolCount;
  final Map<String, SyncRun> latestRuns;

  factory SyncStatus.fromJson(Map<String, dynamic> json) {
    final rawLatest = json['latestRuns'];
    final parsedLatest = <String, SyncRun>{};
    if (rawLatest is Map) {
      for (final entry in rawLatest.entries) {
        if (entry.value is Map) {
          parsedLatest[entry.key.toString()] = SyncRun.fromJson(
            Map<String, dynamic>.from(entry.value as Map),
          );
        }
      }
    }
    return SyncStatus(
      running: json['running'] == true,
      currentJob: json['currentJob']?.toString(),
      stopRequested: json['stopRequested'] == true,
      latestDailyOhlcDate: json['latestDailyOhlcDate']?.toString(),
      latestIndexDate: json['latestIndexDate']?.toString(),
      latestSessionDate: json['latestSessionDate']?.toString(),
      latestShareReportDate: json['latestShareReportDate']?.toString(),
      symbolCount: (json['symbolCount'] as num?)?.toInt() ?? 0,
      latestRuns: parsedLatest,
    );
  }

  @override
  List<Object?> get props => [
    running,
    currentJob,
    stopRequested,
    latestDailyOhlcDate,
    latestIndexDate,
    latestSessionDate,
    latestShareReportDate,
    symbolCount,
    latestRuns,
  ];
}

class JwksInfo extends Equatable {
  const JwksInfo({
    this.keyCount = 0,
    this.kids = const [],
    this.activeKid,
    this.algorithm,
  });

  final int keyCount;
  final List<String> kids;
  final String? activeKid;
  final String? algorithm;

  factory JwksInfo.fromJson(Map<String, dynamic> json) {
    final rawKeys = (json['keys'] as List?) ?? const [];
    final kids = <String>[];
    String? alg;
    for (final item in rawKeys) {
      if (item is Map) {
        final kid = item['kid']?.toString();
        if (kid != null && kid.isNotEmpty) {
          kids.add(kid);
        }
        alg ??= item['alg']?.toString() ?? item['kty']?.toString();
      }
    }
    return JwksInfo(
      keyCount: rawKeys.length,
      kids: kids,
      activeKid: kids.isNotEmpty ? kids.first : null,
      algorithm: alg,
    );
  }

  @override
  List<Object?> get props => [keyCount, kids, activeKid, algorithm];
}

class SyncRepository {
  SyncRepository(this._dio);

  final Dio _dio;

  Future<SyncStatus> getStatus() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.syncStatus,
      );
      return SyncStatus.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<SyncRun>> listRuns({int limit = 50}) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        ApiEndpoints.syncRuns,
        queryParameters: {'limit': limit},
      );
      final raw = response.data ?? const [];
      return raw
          .whereType<Map>()
          .map((e) => SyncRun.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<SyncRun>> run({
    List<String>? jobs,
    String? from,
    String? to,
    List<String>? symbols,
    List<String>? indexes,
    bool async = true,
  }) async {
    try {
      final payload = <String, dynamic>{
        'jobs': jobs ?? const <String>[],
        if (from != null && from.isNotEmpty) 'from': from,
        if (to != null && to.isNotEmpty) 'to': to,
        if (symbols != null && symbols.isNotEmpty) 'symbols': symbols,
        if (indexes != null && indexes.isNotEmpty) 'indexes': indexes,
        'async': async,
      };
      final response = await _dio.post<List<dynamic>>(
        ApiEndpoints.syncRun,
        data: payload,
      );
      final raw = response.data ?? const [];
      return raw
          .whereType<Map>()
          .map((e) => SyncRun.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<SyncStatus> stop() async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.syncStop,
      );
      return SyncStatus.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<JwksInfo> getJwks() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.jwks);
      return JwksInfo.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
