import 'package:cupertino_ui/cupertino_ui.dart';

/// Bảng màu theo ngữ nghĩa: đặt tên theo **vai trò** (nền, chữ, nút...), không theo
/// tên màu. Widget lấy bằng `context.palette` (xem `theme_context.dart`), tự đổi theo
/// giao diện sáng/tối.
///
/// Bộ sáng: Xanh ngọc. Bộ tối: Vàng premium. Phong cách neumorphism: khối nổi/lõm
/// nhờ hai bóng [shadowLight] và [shadowDark], nên [surface] trùng màu [background].
///
/// Mọi màu chữ đạt tương phản tối thiểu 4,5:1 trên [background].
@immutable
class AppPalette {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.outline,
    required this.shadowLight,
    required this.shadowDark,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.onAccent,
    required this.danger,
    required this.statusSuccess,
    required this.statusWarning,
    required this.statusInfo,
  });

  // ── Nền ─────────────────────────────────────────────────────────────

  /// Nền của cả màn hình (`CupertinoPageScaffold`).
  final Color background;

  /// Nền của khối, thẻ, ô nhập, nút neumorphism. Trùng [background]: khối nổi
  /// lên nhờ bóng chứ không nhờ khác màu.
  final Color surface;

  /// Nền của lớp nổi trên cùng: bottom sheet, popup, menu, nhãn giá trên con trỏ biểu đồ,
  /// nền khi nhấn vào một hàng. Sáng hơn [background] một nấc.
  final Color surfaceElevated;

  /// Viền mảnh, đường kẻ phân cách.
  final Color outline;

  // ── Bóng neumorphism ────────────────────────────────────────────────

  /// Bóng sáng, lệch lên góc trên trái của khối.
  final Color shadowLight;

  /// Bóng tối, lệch xuống góc dưới phải của khối.
  final Color shadowDark;

  // ── Chữ ─────────────────────────────────────────────────────────────

  /// Chữ chính: tiêu đề, nội dung, chữ người dùng gõ vào ô nhập.
  final Color textPrimary;

  /// Chữ phụ: mô tả, placeholder, icon trong ô nhập, nhãn, thời điểm, tab chưa chọn.
  final Color textSecondary;

  // ── Nút và tương tác ────────────────────────────────────────────────

  /// Màu nhấn: chữ nút chính, link, icon nổi bật, tab đang chọn, con trỏ nhập.
  final Color accent;

  /// Chữ/icon đặt **trên nền** [accent] (khi nút được tô đặc màu accent).
  final Color onAccent;

  // ── Trạng thái ──────────────────────────────────────────────────────

  /// Lỗi và cảnh báo: viền + chữ báo lỗi dưới ô nhập, nút xoá, hành động nguy hiểm.
  /// Cố ý tách khỏi màu "giảm" của thị trường (`context.market.down`) dù hiện cùng
  /// tông, để đổi một bên không ảnh hưởng bên kia.
  final Color danger;

  /// Trạng thái hệ thống/Admin (khác với màu thị trường `context.market`).
  final Color statusSuccess;
  final Color statusWarning;
  final Color statusInfo;

  /// Tối – Vàng premium.
  static const dark = AppPalette(
    background: Color(0xFF211F1B),
    surface: Color(0xFF211F1B),
    surfaceElevated: Color(0xFF2C2924),
    outline: Color(0xFF3A3630),
    shadowLight: Color(0xFF2D2A25),
    shadowDark: Color(0xFF151410),
    textPrimary: Color(0xFFF1ECE2), // 14,0:1
    textSecondary: Color(0xFFB3AA9A), // 7,2:1
    accent: Color(0xFFE0B04A), // 8,2:1
    onAccent: Color(0xFF211F1B),
    danger: Color(0xFFFF6161), // 5,6:1
    statusSuccess: Color(0xFF34D27A),
    statusWarning: Color(0xFFF5C542),
    statusInfo: Color(0xFF60A5FA),
  );

  /// Sáng – Xanh ngọc.
  static const light = AppPalette(
    background: Color(0xFFE4EEEC),
    surface: Color(0xFFE4EEEC),
    surfaceElevated: Color(0xFFF2F7F6),
    outline: Color(0xFFB4C8C4),
    shadowLight: Color(0xFFFFFFFF),
    shadowDark: Color(0xFFB4C8C4),
    textPrimary: Color(0xFF13302B), // 11,9:1
    textSecondary: Color(0xFF43594F), // 6,4:1
    accent: Color(0xFF0F766E), // 4,6:1
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFC62828), // 4,8:1
    statusSuccess: Color(0xFF0F7A3D),
    statusWarning: Color(0xFFB45309),
    statusInfo: Color(0xFF1D4ED8),
  );
}
