import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

/// Mã thiết bị gửi trong header `x-device-id`.
///
/// Sinh MỘT lần ở lần mở app đầu tiên rồi lưu lại. Không được sinh mới mỗi lần,
/// nếu không backend sẽ coi mỗi lần đăng nhập là một thiết bị lạ.
abstract final class DeviceId {
  static const _key = 'device_id';

  static String loadOrCreate(SharedPreferences prefs) {
    final saved = prefs.getString(_key);
    if (saved != null) return saved;
    final id = _uuidV4();
    prefs.setString(_key, id);
    return id;
  }

  /// UUID phiên bản 4 (ngẫu nhiên), không cần package ngoài.
  static String _uuidV4() {
    final rnd = Random.secure();
    final b = List<int>.generate(16, (_) => rnd.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40; // phiên bản 4
    b[8] = (b[8] & 0x3f) | 0x80; // biến thể RFC 4122
    final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
        '${h.substring(16, 20)}-${h.substring(20)}';
  }
}
