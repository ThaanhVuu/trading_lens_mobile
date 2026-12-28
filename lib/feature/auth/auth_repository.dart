import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/http/api_error.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/feature/auth/auth_models.dart';
import 'package:dio/dio.dart';

/// Khớp `app.registration.user.otp.rule.resent-otp-cooldown` của backend.
const otpResendCooldown = Duration(seconds: 60);

/// Mã OTP vừa gửi. Trong cooldown backend từ chối gửi mã mới, nên app phải tự
/// nhớ để mở lại hộp thoại khi người dùng lỡ đóng.
typedef _PendingOtp = ({String secret, String token, DateTime sentAt});

class AuthRepository {
  AuthRepository(this._dio, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final Dio _dio;
  final DateTime Function() _now;
  final Map<String, _PendingOtp> _pending = {};

  static String _registerKey(String email) =>
      'register:${email.trim().toLowerCase()}';

  Duration _left(_PendingOtp? otp) {
    if (otp == null) return Duration.zero;
    final left = otpResendCooldown - _now().difference(otp.sentAt);
    return left.isNegative ? Duration.zero : left;
  }

  _PendingOtp? _active(String key, [String? secret]) {
    final otp = _pending[key];
    if (_left(otp) == Duration.zero) return null;
    return secret == null || otp!.secret == secret ? otp : null;
  }

  void _remember(String key, {String secret = '', String token = ''}) =>
      _pending[key] = (secret: secret, token: token, sentAt: _now());

  /// Thời gian còn lại trước khi được gửi lại mã đăng ký.
  Duration registerCooldownLeft(String email) =>
      _left(_pending[_registerKey(email)]);

  /// Thời gian còn lại trước khi được gửi lại mã thiết bị.
  Duration deviceCooldownLeft(String verifyDeviceToken) => _left(
    _pending.values.where((o) => o.token == verifyDeviceToken).firstOrNull,
  );

  Future<LoginOutcome> login({
    required String identifier,
    required String password,
  }) async {
    final key = 'login:${identifier.trim().toLowerCase()}';
    final pending = _active(key, password);
    if (pending != null) {
      return LoginDeviceOtpRequired(
        deviceId: '',
        verifyDeviceToken: pending.token,
      );
    }
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.login,
        data: {'username': identifier.trim(), 'password': password},
        options: Options(
          validateStatus: (s) =>
              s != null && ((s >= 200 && s < 300) || s == 409),
        ),
      );
      final outcome = _parseLoginResponse(response);
      if (outcome is LoginDeviceOtpRequired) {
        _remember(key, secret: password, token: outcome.verifyDeviceToken);
      }
      return outcome;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<LoginOutcome> selectAccount({
    required String challengeToken,
    required String selectedUserId,
  }) async {
    final key = 'user:$selectedUserId';
    final pending = _active(key);
    if (pending != null) {
      return LoginDeviceOtpRequired(
        deviceId: '',
        verifyDeviceToken: pending.token,
      );
    }
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.selectAccount,
        data: {
          'challengeToken': challengeToken,
          'selectedUserId': selectedUserId,
        },
        options: Options(
          validateStatus: (s) =>
              s != null && ((s >= 200 && s < 300) || s == 409),
        ),
      );
      final outcome = _parseLoginResponse(response);
      if (outcome is LoginDeviceOtpRequired) {
        _remember(key, token: outcome.verifyDeviceToken);
      }
      return outcome;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<AuthenticatedSession> verifyDeviceOtp({
    required String verifyDeviceToken,
    required String otp,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.verifyDeviceOtp,
        data: {'verifyDeviceToken': verifyDeviceToken, 'otp': otp.trim()},
      );
      _pending.removeWhere((_, o) => o.token == verifyDeviceToken);
      return AuthenticatedSession.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final key = _registerKey(email);
    final secret = '${username.trim()}\n$password';
    if (_active(key, secret) != null) return;
    try {
      await _dio.post<void>(
        ApiEndpoints.register,
        data: {
          'username': username.trim(),
          'email': email.trim(),
          'password': password,
        },
      );
      _remember(key, secret: secret);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<AuthenticatedSession> confirmRegister({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.registerConfirm,
        data: {'email': email.trim(), 'otp': otp.trim()},
      );
      _pending.remove(_registerKey(email));
      return AuthenticatedSession.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  LoginOutcome _parseLoginResponse(Response<Map<String, dynamic>> response) {
    final data = response.data ?? const <String, dynamic>{};
    final status = response.statusCode ?? 500;

    if (status == 200 && data['accessToken'] != null) {
      return LoginAuthenticated(AuthenticatedSession.fromJson(data));
    }
    if (status == 202 && data['verifyDeviceToken'] != null) {
      return LoginDeviceOtpRequired(
        deviceId: data['deviceId']?.toString() ?? '',
        verifyDeviceToken: data['verifyDeviceToken']?.toString() ?? '',
      );
    }
    if (status == 409 && data['challengeToken'] != null) {
      final rawOpts = (data['accountOptions'] as List?) ?? const [];
      return LoginAccountSelectionRequired(
        challengeToken: data['challengeToken'].toString(),
        accountOptions: rawOpts
            .whereType<Map>()
            .map((e) => AccountOption.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        expiresAt: data['expiresAt']?.toString(),
      );
    }

    final parsed = ApiError.tryParse(data);
    throw ApiException(
      parsed?.code ?? ApiException.unknown,
      parsed?.messages ?? const [],
    );
  }

  /// Gửi OTP đặt lại mật khẩu vào email của tài khoản.
  Future<void> forgotPassword(String username) =>
      _post(ApiEndpoints.passwordForgot, {'username': username});

  Future<void> resetPassword({
    required String username,
    required String otp,
    required String newPassword,
  }) => _post(ApiEndpoints.passwordReset, {
    'username': username,
    'otp': otp,
    'newPassword': newPassword,
  });

  static const _passwordKey = 'password-change';

  /// Thời gian còn lại trước khi được gửi lại mã đổi mật khẩu.
  Duration get passwordCooldownLeft => _left(_pending[_passwordKey]);

  /// Máy chủ kiểm tra hai mật khẩu, đạt thì mới gửi OTP vào email.
  Future<void> requestPasswordChange({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _post(ApiEndpoints.passwordChangeOtp, {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });
      _remember(_passwordKey);
    } on ApiException catch (e) {
      // Hai mật khẩu đã đạt, chỉ là mã vừa gửi vẫn còn dùng được.
      if (e.code == 'common.too_many_requests' &&
          _active(_passwordKey) != null) {
        return;
      }
      rethrow;
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String otp,
    required String newPassword,
  }) async {
    await _post(ApiEndpoints.passwordChange, {
      'currentPassword': currentPassword,
      'otp': otp,
      'newPassword': newPassword,
    });
    _pending.remove(_passwordKey);
  }

  Future<void> _post(String path, [Map<String, dynamic>? data]) async {
    try {
      await _dio.post<void>(path, data: data);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
