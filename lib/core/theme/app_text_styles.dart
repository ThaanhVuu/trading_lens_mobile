import 'package:cupertino_ui/cupertino_ui.dart';

import 'app_colors.dart';

/// Thang cỡ chữ (DESIGN.md mục 3). Chưa có màu: màu lấy từ theme (xem [textTheme]) hoặc
/// `copyWith(color: ...)` ở nơi dùng.
///
/// Phông Inter: tải file phông vào `assets/fonts` và khai báo trong `pubspec.yaml` thì app dùng
/// Inter; chưa khai báo thì Flutter tự rơi về phông mặc định, không lỗi.
abstract final class AppTextStyles {
  static const String fontFamily = 'Inter';

  /// Số cùng độ rộng, để các chữ số thẳng cột.
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// Giá lớn ở màn chi tiết mã.
  static const TextStyle displayPrice = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    height: 36 / 32,
    fontWeight: FontWeight.w600,
    fontFeatures: _tabular,
  );

  /// Tiêu đề màn hình.
  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w800,
  );

  /// Mã chứng khoán, tiêu đề thẻ.
  static const TextStyle headline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w600,
  );

  /// Nội dung.
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
  );

  /// Giá, khối lượng trong danh sách.
  static const TextStyle bodyNumber = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    fontFeatures: _tabular,
  );

  /// Nhãn, chip, thời điểm.
  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
  );

  /// Số trong chip và nhãn nhỏ (như [label] nhưng số thẳng cột).
  static const TextStyle labelNumber = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    fontFeatures: _tabular,
  );

  /// Chú thích dưới biểu đồ.
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w400,
  );

  /// Gắn thang cỡ chữ vào `CupertinoTextThemeData` để các widget Cupertino chuẩn (thanh tiêu đề,
  /// nút, tab bar, ô nhập) cũng dùng đúng cỡ chữ và màu.
  static CupertinoTextThemeData textTheme() {
    CupertinoDynamicColor c(Color light, Color dark) =>
        CupertinoDynamicColor.withBrightness(color: light, darkColor: dark);

    final primary = c(
      AppPalette.light.textPrimary,
      AppPalette.dark.textPrimary,
    );
    final secondary = c(
      AppPalette.light.textSecondary,
      AppPalette.dark.textSecondary,
    );
    final accent = c(AppPalette.light.accent, AppPalette.dark.accent);

    return CupertinoTextThemeData(
      textStyle: body.copyWith(color: primary),
      actionTextStyle: headline.copyWith(
        fontSize: 14,
        height: 20 / 14,
        color: accent,
      ),
      tabLabelTextStyle: label.copyWith(color: secondary),
      navTitleTextStyle: headline.copyWith(color: primary),
      navLargeTitleTextStyle: title.copyWith(
        fontSize: 28,
        height: 34 / 28,
        color: primary,
      ),
      navActionTextStyle: body.copyWith(color: accent),
    );
  }
}
