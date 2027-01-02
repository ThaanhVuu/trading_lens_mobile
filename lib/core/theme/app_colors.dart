import 'package:cupertino_ui/cupertino_ui.dart';

import 'app_style.dart';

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
    this.glassSunken = const Color(0x00000000),
    this.glassBackdrop = const [],
    Color? accentFill,
  }) : accentFill = accentFill ?? accent;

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

  // ── Riêng kiểu kính (liquid glass) ──────────────────────────────────

  /// Nền của rãnh lõm: ô nhập, mục đang chọn. Hai kiểu phẳng cũng dùng.
  final Color glassSunken;

  /// Màu nền rồi ba quầng sáng phía sau kính.
  final List<Color> glassBackdrop;

  // ── Riêng hai kiểu phẳng ────────────────────────────────────────────

  /// Nền nút tô đặc, chữ trên đó là [onAccent]. Trên nền tối, [accent] phải sáng để làm
  /// chữ nên không tô nút được.
  final Color accentFill;

  static AppPalette of(AppStyle style, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (style) {
      AppStyle.neumorphic => isDark ? dark : light,
      AppStyle.glass => isDark ? glassDark : glassLight,
      AppStyle.lens => isDark ? lensDark : lensLight,
      AppStyle.frost => isDark ? frostDark : frostLight,
      AppStyle.tradingView => isDark ? tradingViewDark : tradingViewLight,
      AppStyle.ssi => isDark ? ssiDark : ssiLight,
    };
  }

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

  /// Kính tối: nền xanh đêm. [surface] trong suốt một phần, [shadowLight] là viền sáng.
  /// Tương phản trên nền sáng nhất được kiểm ở `glass_style_test.dart`.
  static const glassDark = AppPalette(
    background: Color(0x00000000),
    surface: Color(0x12FFFFFF),
    surfaceElevated: Color(0xD91B2238),
    outline: Color(0xFF3B4663),
    shadowLight: Color(0x73FFFFFF),
    shadowDark: Color(0x59000000),
    textPrimary: Color(0xFFF4F7FF),
    textSecondary: Color(0xFFC3CBE0),
    accent: Color(0xFF7FD0FF),
    onAccent: Color(0xFF071525),
    danger: Color(0xFFFF8A8A),
    statusSuccess: Color(0xFF34D27A),
    statusWarning: Color(0xFFF5C542),
    statusInfo: Color(0xFF8FC1FF),
    glassSunken: Color(0x40000000),
    glassBackdrop: [
      Color(0xFF0B1020),
      Color(0xFF18214F),
      Color(0xFF08323F),
      Color(0xFF2A1846),
    ],
  );

  /// Kính sáng: nền phấn xanh, tím.
  static const glassLight = AppPalette(
    // Trắng trong suốt, không phải đen: thanh tiêu đề dựa vào màu này để chọn
    // icon trạng thái đậm hay nhạt.
    background: Color(0x00FFFFFF),
    surface: Color(0x99FFFFFF),
    surfaceElevated: Color(0xE6F8FAFF),
    outline: Color(0xFFC3CDE3),
    shadowLight: Color(0xF2FFFFFF),
    shadowDark: Color(0x2E2B3F73),
    textPrimary: Color(0xFF111A33),
    textSecondary: Color(0xFF3F4A66),
    accent: Color(0xFF0A55C4),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFB71C1C),
    statusSuccess: Color(0xFF0B6B34),
    statusWarning: Color(0xFF8F4207),
    statusInfo: Color(0xFF1D4ED8),
    glassSunken: Color(0x14203050),
    glassBackdrop: [
      Color(0xFFEEF3FF),
      Color(0xFFCFE0FF),
      Color(0xFFDDF3F0),
      Color(0xFFE9DBFF),
    ],
  );

  /// Liquid Glass 2, bản tối. [surface] là màu phủ lên kính, [glassBackdrop] là màu nền
  /// rồi màu các dải uốn phía sau.
  static const lensDark = AppPalette(
    background: Color(0x00000000),
    surface: Color(0x80141417),
    surfaceElevated: Color(0xD91D1D22),
    outline: Color(0xFF454A57),
    shadowLight: Color(0xBFFFFFFF),
    shadowDark: Color(0x66000000),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFD0D3DB),
    accent: Color(0xFF94C8FF),
    onAccent: Color(0xFF071525),
    danger: Color(0xFFFF9C95),
    statusSuccess: Color(0xFF34D27A),
    statusWarning: Color(0xFFF5C542),
    statusInfo: Color(0xFF94C8FF),
    glassSunken: Color(0x40000000),
    glassBackdrop: [
      Color(0xFF1A2340),
      Color(0xFF0F1220),
      Color(0xFF2B4275),
      Color(0xFF4A2F63),
      Color(0xFF1C4A61),
      Color(0xFF6A3A3E),
    ],
  );

  /// Liquid Glass 2, bản sáng.
  static const lensLight = AppPalette(
    background: Color(0x00FFFFFF),
    surface: Color(0x80FFFFFF),
    surfaceElevated: Color(0xE6FAFAFC),
    outline: Color(0xFFBFC7D6),
    shadowLight: Color(0xE6FFFFFF),
    shadowDark: Color(0x33203050),
    textPrimary: Color(0xFF0E1320),
    textSecondary: Color(0xFF3B4254),
    accent: Color(0xFF0A4CB0),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFAB1717),
    statusSuccess: Color(0xFF0B6B34),
    statusWarning: Color(0xFF8F4207),
    statusInfo: Color(0xFF1D4ED8),
    glassSunken: Color(0x14203050),
    glassBackdrop: [
      Color(0xFFE4ECFB),
      Color(0xFFF6F8FD),
      Color(0xFFC3D8FC),
      Color(0xFFDDD2FA),
      Color(0xFFBFE6EC),
      Color(0xFFFAD3C6),
    ],
  );

  /// Kính mờ sáng: nền xám nhạt. Bề mặt do `FrostMaterial` vẽ, ở đây chỉ có màu chữ và
  /// màu lớp nổi. [onAccent] là chữ đen, nằm trên nút kính xanh chứ không nằm trên [accent].
  static const frostLight = AppPalette(
    background: Color(0x00CECECE),
    surface: Color(0x00CECECE),
    surfaceElevated: Color(0xF2D9D9DA),
    outline: Color(0xFFB2B2B5),
    shadowLight: Color(0xD9FFFFFF),
    shadowDark: Color(0x40000000),
    textPrimary: Color(0xFF0C0D10),
    textSecondary: Color(0xFF45454A),
    accent: Color(0xFF1F458C),
    onAccent: Color(0xFF0C0D10),
    danger: Color(0xFF951717),
    statusSuccess: Color(0xFF0A552A),
    statusWarning: Color(0xFF6E3A00),
    statusInfo: Color(0xFF1F438C),
  );

  /// Kính mờ tối: nền xám than.
  static const frostDark = AppPalette(
    background: Color(0x0027282B),
    surface: Color(0x0027282B),
    surfaceElevated: Color(0xF2333438),
    outline: Color(0xFF4A4B51),
    shadowLight: Color(0x4DFFFFFF),
    shadowDark: Color(0x80000000),
    textPrimary: Color(0xFFF3F3F5),
    textSecondary: Color(0xFFB9BAC1),
    accent: Color(0xFF9FC2F7),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFFF8F8F),
    statusSuccess: Color(0xFF34D27A),
    statusWarning: Color(0xFFF5C542),
    statusInfo: Color(0xFF9FC2F7),
  );

  /// TradingView tối: nền xanh than.
  static const tradingViewDark = AppPalette(
    background: Color(0xFF131722),
    surface: Color(0xFF1E222D),
    surfaceElevated: Color(0xFF2A2E39),
    outline: Color(0xFF363A45),
    shadowLight: Color(0x00000000),
    shadowDark: Color(0x66000000),
    textPrimary: Color(0xFFD1D4DC),
    textSecondary: Color(0xFFA3A6AF),
    accent: Color(0xFF7AA2FF),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFFF7A85),
    statusSuccess: Color(0xFF2BB89F),
    statusWarning: Color(0xFFF5C542),
    statusInfo: Color(0xFF7AA2FF),
    glassSunken: Color(0xFF2A2E39),
    accentFill: Color(0xFF2962FF),
  );

  /// TradingView sáng: nền trắng, thẻ tách nhau bằng viền.
  static const tradingViewLight = AppPalette(
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFF0F3FA),
    outline: Color(0xFFE0E3EB),
    shadowLight: Color(0x00FFFFFF),
    shadowDark: Color(0x33131722),
    textPrimary: Color(0xFF131722),
    textSecondary: Color(0xFF5D606B),
    accent: Color(0xFF1E53E5),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFC22E3B),
    statusSuccess: Color(0xFF06705F),
    statusWarning: Color(0xFF8F4207),
    statusInfo: Color(0xFF1E53E5),
    glassSunken: Color(0xFFF0F3FA),
    accentFill: Color(0xFF2962FF),
  );

  /// SSI tối: nền đen xám.
  static const ssiDark = AppPalette(
    background: Color(0xFF121214),
    surface: Color(0xFF1C1C1F),
    surfaceElevated: Color(0xFF29292D),
    outline: Color(0xFF38383D),
    shadowLight: Color(0x00000000),
    shadowDark: Color(0x80000000),
    textPrimary: Color(0xFFF5F5F6),
    textSecondary: Color(0xFFACACB3),
    accent: Color(0xFFFF7A7D),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFFF7A7D),
    statusSuccess: Color(0xFF2EDB76),
    statusWarning: Color(0xFFFFD43B),
    statusInfo: Color(0xFF7DB7FF),
    glassSunken: Color(0xFF29292D),
    accentFill: Color(0xFFD71F2B),
  );

  /// SSI sáng: thẻ trắng trên nền xám nhạt.
  static const ssiLight = AppPalette(
    background: Color(0xFFF3F4F6),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFF7F8FA),
    outline: Color(0xFFDCDEE3),
    shadowLight: Color(0x00FFFFFF),
    shadowDark: Color(0x33000000),
    textPrimary: Color(0xFF17181C),
    textSecondary: Color(0xFF585B64),
    accent: Color(0xFFBE1622),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFBE1622),
    statusSuccess: Color(0xFF0B6B34),
    statusWarning: Color(0xFF8F4207),
    statusInfo: Color(0xFF1D4ED8),
    glassSunken: Color(0xFFECEEF1),
    accentFill: Color(0xFFD71F2B),
  );
}
