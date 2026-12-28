import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_painter.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Mặt kính của thanh chọn: một viên thuốc liền, ô đang chọn nhuộm màu và cắt thẳng.
/// [start], [end] là vị trí ô đó theo tỉ lệ bề ngang.
class FrostSegments extends StatelessWidget {
  const FrostSegments({
    super.key,
    required this.start,
    required this.end,
    required this.height,
    required this.child,
  });

  final double start;
  final double end;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final material = context.frost;
    return TweenAnimationBuilder<Offset>(
      tween: Tween(end: Offset(start, end)),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder: (context, span, child) => CustomPaint(
        painter: FrostPainter(
          radius: height / 2,
          tone: material.groove,
          lip: (height * 0.13).clamp(3.5, 6),
          segment: (span.dx, span.dy),
          segmentColors: material.grooveActive,
          segmentGlow: material.grooveGlow,
        ),
        child: child,
      ),
      child: SizedBox(height: height, child: child),
    );
  }
}
