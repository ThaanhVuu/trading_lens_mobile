import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:dio/dio.dart';

/// Bản tin cuối phiên, cả hệ thống dùng chung một bản mỗi ngày.
class Digest {
  Digest.fromJson(Map<String, dynamic> json)
    : tradingDate = json['tradingDate']?.toString() ?? '',
      title = json['title']?.toString() ?? '',
      points = [for (final p in json['points'] as List? ?? const []) '$p'],
      aiWritten = json['aiWritten'] == true;

  final String tradingDate;
  final String title;
  final List<String> points;

  /// False khi bản tin được ghép từ số liệu vì không gọi được AI.
  final bool aiWritten;
}

class DigestMover {
  DigestMover.fromJson(Map<String, dynamic> json)
    : symbol = json['symbol']?.toString() ?? '',
      close = (json['close'] as num?)?.toDouble() ?? 0,
      changePct = (json['changePct'] as num?)?.toDouble();

  final String symbol;
  final double close;
  final double? changePct;
}

/// Phần của riêng người dùng: các mã đang theo dõi hoặc đang giữ.
class MyDigest {
  MyDigest.fromJson(Map<String, dynamic> json)
    : subscribed = json['subscribed'] == true,
      movers = [
        for (final e in json['movers'] as List? ?? const [])
          if (e is Map) DigestMover.fromJson(Map<String, dynamic>.from(e)),
      ];

  final bool subscribed;
  final List<DigestMover> movers;
}

class DigestRepository {
  DigestRepository(this._dio);

  final Dio _dio;

  Future<Digest> fetch() async =>
      Digest.fromJson(await _get(ApiEndpoints.digest));

  Future<MyDigest> fetchMine() async =>
      MyDigest.fromJson(await _get(ApiEndpoints.digestMine));

  Future<bool> isTelegramLinked() async =>
      (await _get(ApiEndpoints.telegramLink))['linked'] == true;

  Future<void> setSubscribed(bool subscribed) async {
    try {
      await (subscribed
          ? _dio.put<void>(ApiEndpoints.digestSubscription)
          : _dio.delete<void>(ApiEndpoints.digestSubscription));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Map<String, dynamic>> _get(String path) async {
    try {
      return (await _dio.get<Map<String, dynamic>>(path)).data ?? const {};
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
