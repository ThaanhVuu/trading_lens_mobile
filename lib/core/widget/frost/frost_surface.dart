import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/frost_tone.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_painter.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Quy tắc chung của kiểu kính mờ: đổi số đo quen thuộc của app (bo góc, độ nổi) sang
/// bề dày của kính.
abstract final class FrostMetrics {
  /// Kính cần góc tròn hơn thì viền sáng mới chạy mượt.
  static double radius(double radius) => switch (radius) {
    AppRadius.md => 22,
    AppRadius.sm => 12,
    _ => radius,
  };

  /// Bề dày gờ dưới của nút: nút cao có gờ dày hơn.
  static double lip(double depth, {double? height}) {
    final base = depth * 1.3;
    return height == null ? base : base.clamp(2.5, height * 0.17);
  }

  /// Độ dày của kính trong. Rãnh mảnh thì gần như không có bóng.
  static double clear(double depth, {double? height}) {
    if (height != null && height < 20) return 0.18;
    return (depth * 0.18).clamp(0.3, 0.75);
  }

  /// Nút chính dùng tông xanh đã chỉnh riêng, màu khác thì suy từ màu đó.
  static FrostTone tone(BuildContext context, Color? fill) {
    final material = context.frost;
    if (fill == null) return material.neutral;
    if (fill == context.palette.accent) return material.primary;
    return FrostTone.solid(fill);
  }
}

/// Ô bằng kính pha màu: phần trăm tăng/giảm, nhãn trạng thái, ô nhóm ngành.
class FrostTag extends StatelessWidget {
  const FrostTag({
    super.key,
    required this.color,
    required this.child,
    this.height,
    this.radius = 9,
    this.lip = 2.5,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
  });

  final Color color;
  final Widget child;
  final double? height;
  final double radius;
  final double lip;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: FrostPainter(
      radius: radius,
      lip: lip,
      tone: FrostTone.tinted(color, dark: context.frost.dark),
    ),
    child: Container(
      height: height,
      alignment: height == null ? null : Alignment.center,
      padding: padding,
      child: child,
    ),
  );
}

/// Chữ trên nút và tiêu đề in bóng mờ xuống mặt kính. Kiểu khác thì giữ nguyên.
class FrostTextShadow extends StatelessWidget {
  const FrostTextShadow({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => context.isFrost
      ? DefaultTextStyle.merge(
          style: TextStyle(shadows: context.frost.textShadow),
          child: child,
        )
      : child;
}
