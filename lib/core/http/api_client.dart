import 'package:byte_trading_mobile/core/auth/dpop_signer.dart';
import 'package:byte_trading_mobile/core/auth/token_store.dart';
import 'package:byte_trading_mobile/core/http/auth_dpop_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

abstract final class ApiClient {
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  /// Máy chủ đọc chuỗi này để đặt tên thiết bị trong danh sách đăng nhập.
  static String userAgent(TargetPlatform platform) => switch (platform) {
    TargetPlatform.android => 'ByteTrading (Android Mobile)',
    TargetPlatform.iOS => 'ByteTrading (iPhone)',
    TargetPlatform.macOS => 'ByteTrading (Macintosh)',
    TargetPlatform.windows => 'ByteTrading (Windows)',
    _ => 'ByteTrading (Linux)',
  };

  static Dio createBare({required String deviceId}) {
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
        contentType: Headers.jsonContentType,
        headers: {
          'X-Device-Id': deviceId,
          // Trình duyệt tự đặt User-Agent, chỉ app mới cần tự khai tên máy.
          if (!kIsWeb) 'User-Agent': userAgent(defaultTargetPlatform),
        },
      ),
    );
  }

  static Dio create({
    required String deviceId,
    required String Function() languageCode,
    required TokenStore tokenStore,
    required DpopSigner dpopSigner,
    required Future<void> Function() onSessionExpired,
  }) {
    final dio = createBare(deviceId: deviceId);
    final refreshDio = createBare(deviceId: deviceId);

    for (final client in [dio, refreshDio]) {
      client.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.headers['Accept-Language'] = languageCode();
            handler.next(options);
          },
        ),
      );
    }

    dio.interceptors.add(
      AuthDpopInterceptor(
        deviceId: deviceId,
        tokenStore: tokenStore,
        dpopSigner: dpopSigner,
        refreshDio: refreshDio,
        onSessionExpired: onSessionExpired,
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(requestBody: false, responseBody: false),
      );
    }
    return dio;
  }
}
