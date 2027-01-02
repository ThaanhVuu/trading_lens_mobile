import 'package:byte_trading_mobile/core/widget/lens/lens_glass.dart';
import 'package:byte_trading_mobile/core/widget/flat/flat_surface.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_painter.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_surface.dart';
import 'package:byte_trading_mobile/core/widget/liquid_glass/glass_surface.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class NeuBox extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final double radius;
  final double depth;
  final EdgeInsetsGeometry? padding;

  /// Mặc định là `surface`. Tô `accent` thì chữ bên trong dùng `onAccent`.
  final Color? color;

  const NeuBox({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.radius = AppRadius.md,
    this.depth = 6,
    this.padding,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette; // lấy 1 lần, đỡ gõ lại nhiều lần

    if (context.isFlat) {
      return FlatSurface(
        width: width,
        height: height,
        radius: radius,
        padding: padding,
        color: color,
        child: child,
      );
    }

    if (context.isLens) {
      return LensGlass(
        radius: radius,
        color: color,
        // Khối cao cố định là nút, chip: sáng hơn thẻ một chút.
        lift: height != null && color == null ? 0.06 : 0,
        depth: depth,
        child: Container(
          width: width,
          height: height,
          padding: padding,
          alignment: height != null ? Alignment.center : null,
          child: child,
        ),
      );
    }

    if (context.isGlass) {
      return CustomPaint(
        painter: GlassPainter(
          radius: radius,
          palette: palette,
          color: color,
          depth: depth,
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

    if (context.isFrost) {
      // Khối có chiều cao cố định hoặc tô màu là nút, chip, bong bóng chat: kính mờ dày.
      // Còn lại là thẻ: kính trong.
      final solid = height != null || color != null;
      return CustomPaint(
        painter: solid
            ? FrostPainter(
                radius: FrostMetrics.radius(radius),
                tone: FrostMetrics.tone(context, color),
                lip: FrostMetrics.lip(depth, height: height),
              )
            : ClearPainter(
                radius: FrostMetrics.radius(radius),
                tone: context.frost.clear,
                scale: FrostMetrics.clear(depth),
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

    return Container(
      width: width,
      height: height,
      padding: padding,
      // Chỉ căn giữa khi có chiều cao cố định (nút, logo). Không có height thì để khối
      // ôm vừa nội dung; nếu luôn căn giữa, khối sẽ kéo cao hết chỗ trống (vd. dialog).
      alignment: height != null ? Alignment.center : null,
      decoration: BoxDecoration(
        color: color ?? palette.surface,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: palette.shadowDark,
            offset: Offset(depth, depth),
            blurRadius: depth * 2,
          ),
          BoxShadow(
            color: palette.shadowLight,
            offset: Offset(-depth, -depth),
            blurRadius: depth * 2,
          ),
        ],
      ),
      child: child,
    );
  }
}
