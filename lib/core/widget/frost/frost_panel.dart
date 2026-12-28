import 'dart:ui' as ui;

import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_painter.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Tấm kính trong nằm đè lên nội dung: thanh tab, hộp thoại. Làm mờ phần phía sau rồi phủ
/// thêm nền để chữ luôn rõ.
class FrostPanel extends StatelessWidget {
  const FrostPanel({
    super.key,
    required this.radius,
    required this.fill,
    required this.child,
  });

  final double radius;
  final Color fill;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tone = context.frost.clear;
    return CustomPaint(
      painter: ClearPainter(radius: radius, tone: tone),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: CustomPaint(
            painter: ClearPainter(
              radius: radius,
              tone: tone,
              scale: 0,
              fill: fill,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
