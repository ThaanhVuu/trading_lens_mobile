import 'dart:async';
import 'dart:convert';

import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Giữ một kết nối tới máy chủ khi đã đăng nhập và app đang mở, để biết ngay lúc
/// máy này bị đăng xuất từ xa hoặc danh sách thiết bị thay đổi.
class SessionEvents with WidgetsBindingObserver {
  SessionEvents({required this._dio, required this._session});

  final Dio _dio;
  final AuthSessionCubit _session;
  final _devicesChanged = StreamController<void>.broadcast();

  final _planChanged = StreamController<void>.broadcast();

  CancelToken? _connection;
  Timer? _reconnect;
  int _failures = 0;
  bool _foreground = true;

  static const _backoffSeconds = [1, 2, 5, 15, 30];

  /// Máy chủ gửi nhịp giữ kết nối mỗi 20 giây; im lâu hơn là kết nối đã chết.
  static const _silence = Duration(seconds: 45);

  Stream<void> get devicesChanged => _devicesChanged.stream;

  Stream<void> get planChanged => _planChanged.stream;

  void start() {
    // Trình duyệt chỉ trả dữ liệu khi kết nối đã đóng, nên bản web không dùng được.
    if (kIsWeb) return;
    WidgetsBinding.instance.addObserver(this);
    _session.stream.listen((_) => _sync());
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // `inactive` chỉ là bị che thoáng qua, ví dụ kéo thanh thông báo.
    if (state == AppLifecycleState.inactive) return;
    _foreground = state == AppLifecycleState.resumed;
    _failures = 0;
    _sync();
  }

  void _sync() {
    if (!_foreground || !_session.state.isAuthenticated) {
      _reconnect?.cancel();
      _connection?.cancel();
      _connection = null;
    } else if (_connection == null) {
      _reconnect?.cancel();
      unawaited(_listen());
    }
  }

  Future<void> _listen() async {
    final connection = _connection = CancelToken();
    try {
      final response = await _dio.get<ResponseBody>(
        ApiEndpoints.deviceEvents,
        cancelToken: connection,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: _silence,
        ),
      );
      final lines = response.data!.stream
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter());
      await for (final line in lines) {
        if (!identical(_connection, connection)) return;
        _failures = 0;
        switch (line) {
          case 'event:devices-changed':
            _devicesChanged.add(null);
          case 'event:plan-changed':
            _planChanged.add(null);
          case 'event:signed-out':
            await _session.forceLogout(endedByServer: true);
            return;
        }
      }
    } catch (e) {
      debugPrint('SessionEvents disconnected: $e');
    }
    if (!identical(_connection, connection)) return;
    _connection = null;
    final delay =
        _backoffSeconds[_failures.clamp(0, _backoffSeconds.length - 1)];
    _failures++;
    _reconnect?.cancel();
    _reconnect = Timer(Duration(seconds: delay), _sync);
  }
}
