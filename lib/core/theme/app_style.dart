import 'package:flutter/widgets.dart';

/// Kiểu bề mặt của cả app. Sáng/tối là lựa chọn riêng, kết hợp được với mọi kiểu.
enum AppStyle {
  /// Khối nổi và lõm cùng màu nền (neumorphism).
  neumorphic,

  /// Thẻ kính trong trên nền chuyển màu.
  glass,

  /// Nút kính mờ dày có gờ nổi, thẻ kính trong, trên nền xám.
  frost,

  /// Kính trong mép bẻ cong nền phía sau, như iOS. Bố cục y hệt [glass].
  lens,
}

/// Cho cây widget bên dưới biết đang dùng kiểu nào. Không có thì là neumorphism.
class AppStyleScope extends InheritedWidget {
  const AppStyleScope({super.key, required this.style, required super.child});

  final AppStyle style;

  static AppStyle of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppStyleScope>()?.style ??
      AppStyle.neumorphic;

  @override
  bool updateShouldNotify(AppStyleScope oldWidget) => oldWidget.style != style;
}
