import 'package:cupertino_ui/cupertino_ui.dart';

/// Khoảng cách theo lưới 4 px (DESIGN.md mục 4). Chỉ dùng các bậc này.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Lề ngang của màn hình chuẩn bội số 4 px (DESIGN.md mục 4).
  static const double screenH = lg;
}

/// Bo góc (DESIGN.md mục 4).
abstract final class AppRadius {
  /// Chip, nút nhỏ.
  static const double sm = 8;

  /// Thẻ, ô nhập, nút.
  static const double md = 12;

  /// Hai góc trên của bottom sheet.
  static const double lg = 20;

  /// Bo tròn hoàn toàn (viên thuốc): nút, ô nhập, chip.
  static const double pill = 999;

  static BorderRadius get pillAll => BorderRadius.circular(pill);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get mdAll => BorderRadius.circular(md);
}

/// Kích thước cố định của các thành phần (DESIGN.md mục 4, 5).
abstract final class AppSizes {
  /// Vùng chạm tối thiểu.
  static const double minTouch = 44;

  static const double buttonHeight = 48;
  static const double inputHeight = 52;

  /// Chiều cao một hàng mã chứng khoán (khớp buttonHeight = 48).
  static const double symbolRowHeight = 48;

  /// Chiều cao chip thay đổi giá.
  static const double chipHeight = 24;
}
