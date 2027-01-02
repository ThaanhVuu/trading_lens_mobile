import 'package:byte_trading_mobile/core/widget/flat/flat_surface.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_painter.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_surface.dart';
import 'package:byte_trading_mobile/core/widget/liquid_glass/glass_surface.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/inset_shadow_painter.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Khối **lõm** kiểu neumorphism (DESIGN.md mục 4): cùng màu nền, bóng vẽ vào trong.
/// Dùng cho ô nhập, vòng quanh biểu tượng, rãnh điều khiển, mục đang chọn.
///
/// Đối xứng với [NeuBox] (khối nổi): cùng tham số, chỉ khác hướng bóng.
class NeuInset extends StatelessWidget {
  const NeuInset({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.radius = AppRadius.md,
    this.depth = 4,
    this.padding,
  });

  final Widget child;
  final double? width;
  final double? height;
  final double radius;
  final double depth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    if (context.isFlat) {
      return FlatSurface(
        width: width,
        height: height,
        radius: radius,
        padding: padding,
        sunken: true,
        child: child,
      );
    }

    if (context.isGlass) {
      return CustomPaint(
        painter: GlassPainter(radius: radius, palette: palette, sunken: true),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          alignment: height != null ? Alignment.center : null,
          child: child,
        ),
      );
    }

    if (context.isFrost) {
      return CustomPaint(
        painter: ClearPainter(
          radius: FrostMetrics.radius(radius),
          tone: context.frost.clear,
          scale: FrostMetrics.clear(depth, height: height),
        ),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          alignment: height != null ? Alignment.center : null,
          child: child,
        ),
      );
    }

    // Thứ tự vẽ: nền (DecoratedBox) → bóng lõm (CustomPaint.painter) → nội dung (child).
    // Dùng `painter` (vẽ phía sau child) chứ không dùng `foregroundPainter`,
    // để bóng không đè lên chữ và biểu tượng.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: CustomPaint(
        painter: InsetShadowPainter(
          radius: radius,
          lightColor: palette.shadowLight,
          darkColor: palette.shadowDark,
          depth: depth,
        ),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          // Giống NeuBox: chỉ căn giữa khi có chiều cao cố định.
          alignment: height != null ? Alignment.center : null,
          child: child,
        ),
      ),
    );
  }
}
