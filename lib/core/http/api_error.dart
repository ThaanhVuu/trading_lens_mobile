/// Lỗi backend chuẩn `java-core` (`{"errors": [{"code": "...", "message": "..."}]}`)
/// hoặc dạng đơn (`{"code": "...", "message": "..."}` / `{"code": "...", "messages": [...]}`).
class ApiError {
  const ApiError({required this.code, this.messages = const []});

  final String code;
  final List<String> messages;

  static ApiError? tryParse(Object? data) {
    if (data is! Map) return null;

    // 1. java-core ErrorBody: {"errors": [{"code": "...", "message": "..."}]}
    final errors = data['errors'];
    if (errors is List && errors.isNotEmpty) {
      final first = errors.first;
      if (first is Map && first['code'] is String) {
        final msgs = <String>[];
        for (final item in errors) {
          if (item is Map && item['message'] is String) {
            msgs.add(item['message'] as String);
          }
        }
        return ApiError(code: first['code'] as String, messages: msgs);
      }
    }

    // 2. Legacy / Gateway shape: {"code": "...", "message" / "messages": ...}
    final code = data['code'];
    if (code is! String) return null;

    final rawMessages = data['messages'];
    if (rawMessages is List) {
      return ApiError(
        code: code,
        messages: rawMessages.whereType<String>().toList(),
      );
    }
    final singleMessage = data['message'];
    if (singleMessage is String) {
      return ApiError(code: code, messages: [singleMessage]);
    }
    return ApiError(code: code);
  }
}
