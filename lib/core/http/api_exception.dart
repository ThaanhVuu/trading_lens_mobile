import 'package:byte_trading_mobile/core/http/api_error.dart';
import 'package:dio/dio.dart';

/// Lỗi gọi API dùng chung cho cả app. Chỉ mang [code]; câu hiển thị tra trong ARB
/// bằng `l10n.apiError(e.l10nKey)`.
///
/// Repository nào cũng chỉ cần: `on DioException catch (e) { throw ApiException.fromDio(e); }`
class ApiException implements Exception {
  const ApiException(this.code, [this.messages = const []]);

  /// Code app tự đặt khi backend không trả lời được.
  static const network = 'network';
  static const unknown = 'unknown';

  /// Code của backend (vd. `common.required`) hoặc [network] / [unknown].
  final String code;

  /// Câu backend viết, chỉ để ghi log, không hiện cho người dùng.
  final List<String> messages;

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
            : ApiException(error.code, error.messages);
      default:
        return const ApiException(unknown);
    }
  }

  /// Key tra trong ARB: tên nhánh `select` không được có dấu chấm.
  /// `common.required` → `common_required`.
  String get l10nKey => code.replaceAll('.', '_');

  @override
  String toString() => 'ApiException($code, $messages)';
}
