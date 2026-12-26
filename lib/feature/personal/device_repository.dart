import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:dio/dio.dart';

class LoginDevice {
  const LoginDevice({
    required this.id,
    required this.os,
    required this.browser,
    required this.ip,
    required this.lastSeenAt,
    required this.current,
  });

  factory LoginDevice.fromJson(Map<String, dynamic> json) => LoginDevice(
    id: json['deviceId'] as String,
    os: json['os'] as String? ?? '',
    browser: json['browser'] as String? ?? '',
    ip: json['ip'] as String?,
    lastSeenAt: DateTime.tryParse(json['lastSeenAt'] as String? ?? ''),
    current: json['current'] as bool? ?? false,
  );

  final String id;
  final String os;
  final String browser;
  final String? ip;
  final DateTime? lastSeenAt;
  final bool current;

  /// Tên hiển thị; rỗng khi máy chủ không nhận ra máy.
  String get name {
    final parts = [
      if (os.toLowerCase() != 'unknown') os,
      if (browser.toLowerCase() != 'unknown')
        browser == 'ByteTrading'
            ? (MarketFormat.english ? 'app' : 'ứng dụng')
            : browser,
    ];
    return parts.join(' · ');
  }
}

class DeviceRepository {
  DeviceRepository(this._dio);

  final Dio _dio;

  Future<List<LoginDevice>> list() async {
    final response = await _dio.get<List<dynamic>>(ApiEndpoints.devices);
    return [
      for (final item in response.data ?? const [])
        LoginDevice.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<void> revoke(String deviceId) =>
      _dio.delete<void>('${ApiEndpoints.devices}/$deviceId');
}
