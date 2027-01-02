import 'dart:math' as math;

import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Mặt phẳng của hai kiểu TradingView và SSI: màu đặc, viền mảnh, góc vuông hơn, không bóng.
class FlatSurface extends StatelessWidget {
  const FlatSurface({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.radius = AppRadius.md,
    this.padding,
    this.color,
    this.sunken = false,
    this.pressed = 0,
  });

  final Widget child;
  final double? width;
  final double? height;
  final double radius;
  final EdgeInsetsGeometry? padding;

  /// Tô đặc. Màu `accent` được đổi sang `accentFill` để chữ `onAccent` đọc rõ.
  final Color? color;

  /// Ô nhập, rãnh điều khiển.
  final bool sunken;

  /// 0 là bình thường, 1 là đang ấn.
  final double pressed;

  double _radius(BuildContext context) {
    final side = height;
    // Nút và vòng biểu tượng hình tròn vẫn tròn.
    if (side != null && width == side && radius * 2 >= side) return side / 2;
    return math.min(radius, context.isSsi ? 4 : 6);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final fill = color == palette.accent ? palette.accentFill : color;
    final base = fill ?? (sunken ? palette.glassSunken : palette.surface);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          palette.textPrimary.withValues(alpha: 0.1 * pressed),
          base,
        ),
        borderRadius: BorderRadius.circular(_radius(context)),
        border: fill == null ? Border.all(color: palette.outline) : null,
      ),
      child: Container(
        width: width,
        height: height,
        padding: padding,
        // Giống NeuBox: chỉ căn giữa khi có chiều cao cố định.
        alignment: height != null ? Alignment.center : null,
        child: child,
      ),
    );
  }
}
