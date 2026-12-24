/// Kiểm tra định dạng email ở phía app.
///
/// Cố ý đơn giản: chỉ bắt lỗi gõ nhầm rõ ràng (thiếu @, thiếu tên miền, có dấu cách).
/// Email có tồn tại hay không là việc của server.
abstract final class EmailValidator {
  static final _regex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static bool isValid(String email) => _regex.hasMatch(email.trim());
}
