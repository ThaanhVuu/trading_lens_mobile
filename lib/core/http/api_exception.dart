import 'package:byte_trading_mobile/core/http/api_error.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:dio/dio.dart';

/// Lỗi gọi API dùng chung cho cả app. Chỉ mang [code]; câu hiển thị tra trong ARB
/// bằng `l10n.apiError(e.l10nKey)`.
///
/// Repository nào cũng chỉ cần: `on DioException catch (e) { throw ApiException.fromDio(e); }`
class ApiException implements Exception {
  const ApiException(this.code, [this.messages = const [], this.retryAfter]);

  /// Code app tự đặt khi backend không trả lời được.
  static const network = 'network';
  static const unknown = 'unknown';

  /// Code của backend (vd. `common.required`) hoặc [network] / [unknown].
  final String code;

  /// Câu backend viết, chỉ để ghi log, không hiện cho người dùng.
  final List<String> messages;

  /// Phải chờ bao lâu mới được thử lại, khi máy chủ có nói.
  final Duration? retryAfter;

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const ApiException(network);
      case DioExceptionType.badResponse:
        final error = ApiError.tryParse(e.response?.data);
        return error == null
            ? const ApiException(unknown)
            : ApiException(
                error.code,
                error.messages,
                _retryAfter(e.response?.headers.value('retry-after')),
              );
      default:
        return const ApiException(unknown);
    }
  }

  /// Key tra trong ARB: tên nhánh `select` không được có dấu chấm.
  /// `common.required` → `common_required`.
  ///
  /// Có thời gian chờ thì kèm số phút, `apiErrorText` đọc lại.
  String get l10nKey {
    final key = code.replaceAll('.', '_');
    final wait = retryAfter;
    return wait == null ? key : '$key:${(wait.inSeconds / 60).ceil()}';
  }

  static Duration? _retryAfter(String? header) {
    final seconds = int.tryParse(header ?? '');
    return seconds == null ? null : Duration(seconds: seconds);
  }

  @override
  String toString() => 'ApiException($code, $messages)';
}

extension ApiErrorText on AppLocalizations {
  /// Câu hiển thị cho [ApiException.l10nKey], kể cả lỗi phải chờ bao nhiêu phút.
  String apiErrorText(String key) {
    final parts = key.split(':');
    final minutes = parts.length == 2 ? int.tryParse(parts[1]) : null;
    return minutes == null ? apiError(parts[0]) : tooManyAttempts(minutes);
  }
}
