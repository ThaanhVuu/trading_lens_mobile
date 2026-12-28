import 'package:byte_trading_mobile/core/auth/dpop_signer.dart';
import 'package:byte_trading_mobile/core/auth/token_store.dart';
import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:dio/dio.dart';

class AuthDpopInterceptor extends QueuedInterceptorsWrapper {
  AuthDpopInterceptor({
    required this.deviceId,
    required this.tokenStore,
    required this.dpopSigner,
    required this.refreshDio,
    required this.onSessionExpired,
  });

  final String deviceId;
  final TokenStore tokenStore;
  final DpopSigner dpopSigner;
  final Dio refreshDio;
  final Future<void> Function() onSessionExpired;

  bool _isAuthEndpoint(String path) => path.startsWith('/identity/auth/');

  bool _isLogout(String path) =>
      path == ApiEndpoints.logout || path == ApiEndpoints.logoutAll;

  /// Token được backend ràng buộc với khóa DPoP (`cnf.jkt`), nên phải gửi theo
  /// scheme `DPoP` kèm proof có `ath`. Gửi `Bearer` sẽ luôn bị 401.
  Future<void> _attachToken(RequestOptions options, String accessToken) async {
    options.headers['Authorization'] = 'DPoP $accessToken';
    options.headers['DPoP'] = await dpopSigner.createProof(
      method: options.method,
      uri: options.uri,
      accessToken: accessToken,
    );
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers['X-Device-Id'] = deviceId;

    final isAuth = _isAuthEndpoint(options.path);
    final accessToken = !isAuth || _isLogout(options.path)
        ? await tokenStore.readAccessToken()
        : null;

    if (accessToken != null && accessToken.isNotEmpty) {
      await _attachToken(options, accessToken);
    } else if (isAuth) {
      options.headers['DPoP'] = await dpopSigner.createProof(
        method: options.method,
        uri: options.uri,
      );
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final status = err.response?.statusCode;
    final alreadyRetried = request.extra['_dpop_retried'] == true;

    if (status != 401 || _isAuthEndpoint(request.path) || alreadyRetried) {
      handler.next(err);
      return;
    }

    var accessToken = await tokenStore.readAccessToken();
    // Request khác trong hàng đợi có thể đã làm mới token: khi đó chỉ gửi lại.
    if (accessToken == null ||
        request.headers['Authorization'] == 'DPoP $accessToken') {
      try {
        accessToken = await _refresh();
      } on DioException catch (e) {
        // Chỉ đăng xuất khi server từ chối refresh token. Lỗi mạng hay lỗi
        // máy chủ thì giữ phiên để lần sau thử lại.
        final code = e.response?.statusCode;
        if (code == 400 || code == 401 || code == 403) {
          await onSessionExpired();
        }
        await _retryAsGuest(err, handler);
        return;
      }
      if (accessToken == null) {
        await onSessionExpired();
        await _retryAsGuest(err, handler);
        return;
      }
    }

    final retry = request.copyWith(
      headers: {...request.headers},
      extra: {...request.extra, '_dpop_retried': true},
    );
    await _attachToken(retry, accessToken);
    try {
      handler.resolve(await refreshDio.fetch<dynamic>(retry));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  /// Không làm mới được token thì xem như khách: phần công khai vẫn mở được, phần
  /// riêng vẫn bị từ chối như cũ.
  Future<void> _retryAsGuest(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    if (request.method != 'GET' ||
        !request.headers.containsKey('Authorization')) {
      handler.next(err);
      return;
    }
    final headers = {...request.headers}
      ..remove('Authorization')
      ..remove('DPoP');
    try {
      handler.resolve(
        await refreshDio.fetch<dynamic>(request.copyWith(headers: headers)),
      );
    } on DioException {
      handler.next(err);
    }
  }

  /// Trả về access token mới, `null` nếu không còn gì để làm mới.
  Future<String?> _refresh() async {
    final refreshToken = await tokenStore.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;

    final proof = await dpopSigner.createProof(
      method: 'POST',
      uri: Uri.parse(
        '${refreshDio.options.baseUrl}${ApiEndpoints.refreshToken}',
      ),
    );
    final response = await refreshDio.post<Map<String, dynamic>>(
      ApiEndpoints.refreshToken,
      data: {'refreshToken': refreshToken},
      options: Options(headers: {'X-Device-Id': deviceId, 'DPoP': proof}),
    );
    final access = response.data?['accessToken'] as String?;
    final refresh = response.data?['refreshToken'] as String?;
    if (access == null || refresh == null) return null;

    await tokenStore.saveTokens(accessToken: access, refreshToken: refresh);
    return access;
  }
}
