import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:dio/dio.dart';

class LoginDevice {
  const LoginDevice({
    required this.id,
    required this.os,
    required this.browser,
    required this.ip,
    this.location,
    required this.lastSeenAt,
    required this.current,
    this.signedIn = true,
  });

  factory LoginDevice.fromJson(Map<String, dynamic> json) => LoginDevice(
    id: json['deviceId'] as String,
    os: json['os'] as String? ?? '',
    browser: json['browser'] as String? ?? '',
    ip: _publicIp(json['ip'] as String?),
    location: json['location'] as String?,
    lastSeenAt: DateTime.tryParse(json['lastSeenAt'] as String? ?? ''),
    current: json['current'] as bool? ?? false,
    signedIn: json['signedIn'] as bool? ?? true,
  );

  final String id;
  final String os;
  final String browser;
  final String? ip;

  /// Ước tính theo mạng, ví dụ "Hanoi, Việt Nam".
  final String? location;
  final DateTime? lastSeenAt;
  final bool current;

  /// Sai là máy quen đã đăng xuất: đăng nhập lại không cần mã OTP.
  final bool signedIn;

  /// Địa chỉ trong mạng nội bộ không nói lên máy đang ở đâu.
  static String? _publicIp(String? ip) =>
      ip == null ||
          RegExp(
            r'^(10\.|127\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.|::1$|0:0:0:0:0:0:0:1$|f[cd])',
          ).hasMatch(ip)
      ? null
      : ip;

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
